const socketsAvailable = false;
Future<List<String>> localAddresses() async => [];

class LocalSocket {
  static bool validAddress(String host) => false;
  static Future<LocalSocket> open(
    String host,
    int port, {
    required bool listen,
    String? peer,
    required Future<void> Function(Stream<List<int>>, void Function(List<int>))
    onStream,
    required void Function(bool) onState,
    void Function()? onDone,
  }) async =>
      throw UnsupportedError('اتصال الشبكة يتطلب نسخة سطح المكتب أو الهاتف');
  int get port => 0;
  Future<void> close() async {}
}
