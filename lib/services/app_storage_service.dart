import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// خدمة التخزين المحلي الدائم عبر Hive (Local Persistence Service)
/// تحفظ حالة مزوّدات النظام بصيغة JSON، وتعمل في الوضع الذاكري تلقائياً
/// أثناء الاختبارات التي لا تهيئ مسار القرص.
class AppStorageService {
  AppStorageService._();

  static final AppStorageService instance = AppStorageService._();

  static const String boxName = 'vet_principles_erp_v1';

  Box<String>? _box;
  bool _initialized = false;
  bool _flushScheduled = false;
  Future<void>? _activeFlush;
  Future<void>? _closing;
  final Map<String, Map<String, dynamic> Function()> _pendingBuilders = {};
  final Set<String> _failed = {};
  Map<String, String>? _overlay;
  static const sharedKeys = {
    'clinic',
    'lab',
    'financial',
    'accounting',
    'analytic',
    'currency',
    'website',
  };
  final workspaceChanges = StreamController<Set<String>>.broadcast(sync: true);

  bool get isInitialized => _initialized && _box != null && _box!.isOpen;

  Future<void> init() async {
    if (isInitialized) return;
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<String>(boxName);
      _initialized = true;
    } catch (e) {
      debugPrint('AppStorageService init skipped: $e');
      _initialized = false;
      _box = null;
    }
  }

  /// تهيئة صريحة لمسار اختبار محلي لاختبارات الحفظ والاستعادة.
  Future<void> initForTest(String directoryPath) async {
    await close();
    _failed.clear();
    Hive.init(directoryPath);
    _box = await Hive.openBox<String>(boxName);
    _initialized = true;
  }

  Future<void> close() =>
      _closing ??= _close().whenComplete(() => _closing = null);

  Future<void> _close() async {
    do {
      await flushNow();
    } while (_pendingBuilders.isNotEmpty);
    _flushScheduled = false;
    final box = _box;
    _initialized = false;
    if (box != null && box.isOpen) {
      await box.close();
    }
    _box = null;
  }

  Map<String, dynamic>? readMap(String key) {
    if (!isInitialized) return null;
    final raw = _overlay?[key] ?? _box!.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (e) {
      debugPrint('AppStorageService decode error for "$key": $e');
    }
    return null;
  }

  void scheduleSave(String key, Map<String, dynamic> Function() builder) {
    if (!isInitialized || (_overlay != null && sharedKeys.contains(key)))
      return;
    _pendingBuilders[key] = builder;
    if (_flushScheduled) return;
    _flushScheduled = true;
    scheduleMicrotask(() {
      _flushScheduled = false;
      unawaited(flushNow());
    });
  }

  Future<void> flushNow() async {
    if (!isInitialized) return;
    while (_activeFlush != null) {
      await _activeFlush;
    }
    if (!isInitialized || _pendingBuilders.isEmpty) return;
    final completer = Completer<void>();
    _activeFlush = completer.future;
    try {
      while (isInitialized && _pendingBuilders.isNotEmpty) {
        final entries = Map<String, Map<String, dynamic> Function()>.from(
          _pendingBuilders,
        );
        _pendingBuilders.clear();
        final batch = <String, String>{};
        for (final entry in entries.entries) {
          try {
            batch[entry.key] = jsonEncode(entry.value());
          } catch (e) {
            _failed.add(entry.key);
            debugPrint('AppStorageService encode error for "${entry.key}": $e');
          }
        }
        if (batch.length != entries.length) {
          _failed.addAll(entries.keys);
          continue;
        }
        if (isInitialized && batch.isNotEmpty) {
          try {
            final changed = batch.keys
                .where(
                  (k) => sharedKeys.contains(k) && _box!.get(k) != batch[k],
                )
                .toSet();
            await _box!.putAll(batch);
            _failed.removeAll(batch.keys);
            if (changed.isNotEmpty) workspaceChanges.add(changed);
          } catch (e) {
            _failed.addAll(batch.keys);
            debugPrint('AppStorageService write error: $e');
          }
        }
      }
    } finally {
      _activeFlush = null;
      completer.complete();
    }
  }

  Future<void> verifySaved(String key) async {
    await flushNow();
    if (_failed.contains(key)) throw StateError('تعذّر حفظ البيانات المحلية');
    if (isInitialized) await _box!.flush();
  }

  Future<void> settleWorkspace() async {
    await flushNow();
    if (_failed.any(sharedKeys.contains))
      throw StateError('تعذر حفظ بعض بيانات التشغيل');
  }

  bool get workspaceBusy =>
      _activeFlush != null || _pendingBuilders.isNotEmpty || _overlay != null;
  bool get hasBackup => isInitialized && _box!.containsKey('_beforeJoin');
  Map<String, String> get backup =>
      (readMap('_beforeJoin') ?? {}).cast<String, String>();

  Map<String, String> snapshot(Iterable<String> keys) {
    if (!isInitialized ||
        keys.any((k) => !sharedKeys.contains(k) || _failed.contains(k))) {
      throw StateError('البيانات المحلية غير جاهزة');
    }
    return {for (final k in keys) k: _box!.get(k)!};
  }

  Future<void> applyWorkspace(
    Map<String, String> incoming,
    void Function(Set<String>) reload, {
    bool backupFirst = false,
  }) async {
    if (incoming.isEmpty) return;
    if (workspaceBusy) throw StateError('انتظر اكتمال الحفظ');
    final before = snapshot(incoming.keys);
    for (final entry in incoming.entries) {
      final decoded = jsonDecode(entry.value);
      if (decoded is! Map<String, dynamic> ||
          !decoded.keys.toSet().containsAll(readMap(entry.key)!.keys)) {
        throw const FormatException('إصدارات التطبيق غير متطابقة');
      }
    }
    final keys = incoming.keys.toSet();
    final batch = {
      ...incoming,
      if (backupFirst) '_beforeJoin': jsonEncode(snapshot(sharedKeys)),
    };
    _overlay = incoming;
    try {
      reload(keys);
      final write = _box!.putAll(batch);
      _overlay = null;
      await write;
    } catch (_) {
      _overlay = before;
      reload(keys);
      rethrow;
    } finally {
      _overlay = null;
    }
  }

  Future<void> clearAll() async {
    _pendingBuilders.clear();
    if (_activeFlush != null) {
      await _activeFlush;
    }
    _pendingBuilders.clear();
    if (isInitialized) {
      await _box!.clear();
    }
  }
}
