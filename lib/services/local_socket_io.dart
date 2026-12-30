import 'dart:async';
import 'dart:io';

const socketsAvailable = true;
Future<List<String>> localAddresses() async => [
  for (final iface in await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  ))
    for (final address in iface.addresses)
      if (LocalSocket.validAddress(address.address)) address.address,
  '127.0.0.1',
];

class LocalSocket {
  ServerSocket? _server;
  final _active = <Socket>{};
  bool _closed = false;
  int get port => _server?.port ?? 0;

  static bool validAddress(String host) {
    final ip = InternetAddress.tryParse(host);
    if (ip == null || ip.type != InternetAddressType.IPv4) return false;
    final b = ip.rawAddress;
    return ip.isLoopback ||
        b[0] == 10 ||
        (b[0] == 192 && b[1] == 168) ||
        (b[0] == 172 && b[1] >= 16 && b[1] <= 31);
  }

  static Future<LocalSocket> open(
    String host,
    int port, {
    required bool listen,
    String? peer,
    required Future<void> Function(Stream<List<int>>, void Function(List<int>))
    onStream,
    required void Function(bool) onState,
    void Function()? onDone,
  }) async {
    if (!validAddress(host) ||
        (peer != null && !validAddress(peer)) ||
        port < 0 ||
        port > 65535) {
      throw const FormatException('راجع عنوان الشبكة المحلية والمنفذ');
    }
    final link = LocalSocket();
    Future<void> handle(Socket socket) async {
      if (link._closed ||
          !validAddress(socket.remoteAddress.address) ||
          (peer != null && peer != socket.remoteAddress.address) ||
          link._active.length >= (peer == null ? 24 : 1)) {
        socket.destroy();
        return;
      }
      link._active.add(socket);
      onState(true);
      try {
        await onStream(socket, socket.add);
        await socket.flush();
      } catch (_) {
        // A broken stream affects only its own connection.
      } finally {
        socket.destroy();
        link._active.remove(socket);
        if (!link._closed) {
          onState(link._active.isNotEmpty);
          if (!listen) onDone?.call();
        }
      }
    }

    if (listen) {
      final server = await ServerSocket.bind(InternetAddress(host), port);
      link._server = server;
      server.listen(
        handle,
        onError: (Object _) {
          unawaited(link.close());
          onDone?.call();
        },
      );
    } else {
      final socket = await Socket.connect(
        InternetAddress(host),
        port,
        timeout: const Duration(seconds: 6),
      );
      unawaited(handle(socket));
    }
    return link;
  }

  Future<void> close() async {
    _closed = true;
    for (final socket in _active.toList()) {
      socket.destroy();
    }
    await _server?.close();
  }
}
