import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'app_storage_service.dart';
import 'local_socket.dart';

typedef WorkspaceData = Map<String, String>;
typedef ApplyWorkspace = Future<void> Function(WorkspaceData data, bool backup);

String _random(int count) {
  final secure = Random.secure();
  return base64Url.encode(List.generate(count, (_) => secure.nextInt(256)));
}

// Every connection gets a fresh challenge, and request/response contexts are distinct.
class _Channel {
  _Channel(this.key);
  final SecretKey key;
  final cipher = AesGcm.with256bits();
  Future<List<int>> encode(Map<String, dynamic> data, String context) async {
    final bytes = utf8.encode(jsonEncode(data));
    if (bytes.length > 12 * 1024 * 1024) throw StateError('تجاوز حجم المزامنة');
    final box = await cipher.encrypt(
      bytes,
      secretKey: key,
      aad: utf8.encode(context),
    );
    return [...ascii.encode(base64Encode(box.concatenation())), 10];
  }

  Future<Map<String, dynamic>> decode(String line, String context) async {
    final box = SecretBox.fromConcatenation(
      base64Decode(line),
      nonceLength: 12,
      macLength: 16,
    );
    final bytes = await cipher.decrypt(
      box,
      secretKey: key,
      aad: utf8.encode(context),
    );
    return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  }
}

Stream<String> _lines(Stream<List<int>> stream) async* {
  var length = 0;
  await for (final data in stream.timeout(const Duration(seconds: 14))) {
    length += data.length;
    if (length > 17 * 1024 * 1024) throw const FormatException('حجم غير صالح');
    yield ascii.decode(data);
  }
}

enum WorkspaceMode { local, hosting, joining, linked, interrupted, conflict }

class LanWorkspace extends ChangeNotifier {
  LanWorkspace({
    required this.prepare,
    required this.read,
    required this.apply,
    required this.settle,
    required Stream<Set<String>> changes,
  }) {
    _subscription = changes.listen(_changed);
  }
  final Future<void> Function() prepare;
  final Future<void> Function() settle;
  final WorkspaceData Function(Iterable<String>) read;
  final ApplyWorkspace apply;
  late final StreamSubscription<Set<String>> _subscription;
  static const keys = AppStorageService.sharedKeys;
  WorkspaceMode mode = WorkspaceMode.local;
  String address = '';
  String pairingKey = '';
  int port = 0;
  int revision = 0;
  DateTime? lastExchange;
  String problem = '';
  final _versions = <String, int>{};
  final _dirty = <String, int>{};
  int _edits = 0;
  int _epoch = 0;
  bool _writing = false;
  bool _busy = false;
  bool _disposed = false;
  bool get busy => _busy;
  bool get hasPending => _dirty.isNotEmpty;
  LocalSocket? _listener;
  LocalSocket? _outgoing;
  Timer? _timer;
  _Channel? _channel;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  void _changed(Set<String> changed) {
    if (mode == WorkspaceMode.local) return;
    if (mode == WorkspaceMode.hosting) {
      _advance(changed);
    } else {
      for (final k in changed) {
        _dirty[k] = ++_edits;
      }
    }
    _emit();
  }

  void _advance(Iterable<String> changed) {
    revision++;
    for (final k in changed) {
      _versions[k] = revision;
    }
  }

  Future<void> host(String ip, int selectedPort) async {
    if (mode != WorkspaceMode.local || _busy) return;
    _busy = true;
    final epoch = ++_epoch;
    try {
      await prepare();
      if (epoch != _epoch) return;
      read(keys);
      pairingKey = _random(32);
      final channel = _Channel(SecretKey(base64Url.decode(pairingKey)));
      final server = await LocalSocket.open(
        ip,
        selectedPort,
        listen: true,
        onState: (_) {},
        onDone: () {
          if (epoch == _epoch) unawaited(stop());
        },
        onStream: (stream, send) async {
          final challenge = _random(24);
          send(ascii.encode('$challenge\n'));
          final line = await _lines(
            stream,
          ).transform(const LineSplitter()).first;
          final request = await channel.decode(line, 'vet1-in-$challenge');
          if (epoch != _epoch) return;
          final result = await _accept(request, epoch);
          if (epoch == _epoch)
            send(
              await channel.encode(
                result,
                'vet1-out-$challenge-${request['request']}',
              ),
            );
        },
      );
      if (epoch != _epoch) {
        await server.close();
        return;
      }
      _listener = server;
      address = ip;
      port = server.port;
      mode = WorkspaceMode.hosting;
      _advance(keys);
    } catch (_) {
      pairingKey = '';
      rethrow;
    } finally {
      _busy = false;
      _emit();
    }
  }

  Future<Map<String, dynamic>> _accept(
    Map<String, dynamic> request,
    int epoch,
  ) async {
    if (_writing) return {'retry': true};
    _writing = true;
    try {
      await settle();
      if (epoch != _epoch) return {'retry': true};
      final base = request['base'] as int;
      final incoming = (request['data'] as Map).cast<String, String>();
      if (base < 0 ||
          base > revision ||
          (base == 0 && incoming.isNotEmpty) ||
          !keys.containsAll(incoming.keys))
        throw const FormatException();
      final changed = keys.where((k) => (_versions[k] ?? 0) > base).toSet();
      final stale = incoming.keys.where(changed.contains);
      if (stale.any((k) => read([k])[k] != incoming[k])) {
        return {'conflict': true};
      }
      final writes = Map<String, String>.from(incoming)
        ..removeWhere((k, v) => changed.contains(k));
      if (writes.isNotEmpty) {
        await apply(writes, false);
        _advance(writes.keys);
      }
      lastExchange = DateTime.now();
      _emit();
      final refresh = keys.where(
        (k) => (_versions[k] ?? 0) > base && !incoming.containsKey(k),
      );
      return {'revision': revision, 'data': read(refresh)};
    } finally {
      _writing = false;
    }
  }

  Future<void> join(String ip, int selectedPort, String code) async {
    if (mode != WorkspaceMode.local || _busy) return;
    final secret = base64Url.decode(code.trim());
    if (secret.length != 32) throw const FormatException('رمز اقتران غير صالح');
    await prepare();
    if (_disposed || mode != WorkspaceMode.local) return;
    address = ip;
    port = selectedPort;
    _channel = _Channel(SecretKey(secret));
    mode = WorkspaceMode.joining;
    final epoch = ++_epoch;
    await syncNow();
    if (epoch != _epoch) return;
    if (mode != WorkspaceMode.linked) {
      await stop();
      throw Exception('تعذّر الاقتران. تحقق من العنوان والرمز والاتصال');
    }
    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(syncNow()),
    );
  }

  Future<Map<String, dynamic>> _request(
    Map<String, dynamic> payload,
    int epoch,
  ) async {
    final response = Completer<Map<String, dynamic>>();
    final channel = _channel!;
    final link = await LocalSocket.open(
      address,
      port,
      listen: false,
      onState: (_) {},
      onDone: () {
        if (!response.isCompleted)
          response.completeError(StateError('انقطع الاتصال'));
      },
      onStream: (stream, send) async {
        String? challenge;
        final id = _random(24);
        await for (final line in _lines(
          stream,
        ).transform(const LineSplitter())) {
          if (epoch != _epoch) return;
          if (challenge == null) {
            if (line.length != 32) throw const FormatException();
            challenge = line;
            send(
              await channel.encode({
                ...payload,
                'request': id,
              }, 'vet1-in-$challenge'),
            );
          } else {
            final value = await channel.decode(line, 'vet1-out-$challenge-$id');
            if (!response.isCompleted) response.complete(value);
            return;
          }
        }
      },
    );
    if (epoch != _epoch) {
      await link.close();
      throw StateError('توقف الاتصال');
    }
    _outgoing = link;
    try {
      return await response.future.timeout(const Duration(seconds: 18));
    } finally {
      await link.close();
      if (_outgoing == link) _outgoing = null;
    }
  }

  Future<void> syncNow() async {
    if (_busy ||
        ![
          WorkspaceMode.joining,
          WorkspaceMode.linked,
          WorkspaceMode.interrupted,
        ].contains(mode))
      return;
    _busy = true;
    final epoch = _epoch;
    try {
      await settle();
      if (epoch != _epoch) return;
      final sent = Map.of(_dirty);
      if (revision == 0 && sent.isNotEmpty)
        throw StateError('تغيّرت البيانات أثناء الاقتران');
      final reply = await _request({
        'base': revision,
        'data': read(sent.keys),
      }, epoch);
      await settle();
      if (epoch != _epoch || reply['retry'] == true) return;
      final incoming = (reply['data'] as Map? ?? {}).cast<String, String>();
      if (reply['conflict'] == true || incoming.keys.any(_dirty.containsKey)) {
        mode = WorkspaceMode.conflict;
        problem =
            'تعديل متزامن لنفس الوحدة. احتُفظ بالبيانات المحلية وأُوقف الاستبدال.';
        return;
      }
      if (revision == 0 && !incoming.keys.toSet().containsAll(keys))
        throw const FormatException();
      if (incoming.isNotEmpty) await apply(incoming, revision == 0);
      if (epoch != _epoch) return;
      revision = reply['revision'] as int;
      _dirty.removeWhere((k, v) => sent[k] == v);
      mode = WorkspaceMode.linked;
      problem = '';
      lastExchange = DateTime.now();
    } catch (_) {
      if (epoch == _epoch) {
        mode = WorkspaceMode.interrupted;
        problem = 'تعذّر التزامن. التعديلات محلية لحين استعادة الاتصال.';
      }
    } finally {
      _busy = false;
      _emit();
    }
  }

  Future<void> stop() async {
    _epoch++;
    _timer?.cancel();
    mode = WorkspaceMode.local;
    _versions.clear();
    _dirty.clear();
    revision = 0;
    pairingKey = '';
    _channel = null;
    lastExchange = null;
    problem = '';
    final links = [_listener, _outgoing];
    _listener = null;
    _outgoing = null;
    for (final link in links) {
      await link?.close();
    }
    _emit();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    unawaited(stop());
    super.dispose();
  }
}
