/// Splits one quoted amount across tests and heads using integer halalas.
/// Each test gets its own barcode and can be reviewed independently.
class LabSamplePlan {
  final int head;
  final String code;
  final String barcode;
  final double price;
  const LabSamplePlan(this.head, this.code, this.barcode, this.price);

  static List<LabSamplePlan> build({
    required String barcode,
    required int individuals,
    required Map<String, double> testPrices,
    required double total,
  }) {
    if (individuals < 1 ||
        testPrices.isEmpty ||
        !total.isFinite ||
        total < 0 ||
        testPrices.values.any((p) => !p.isFinite || p < 0)) {
      throw Exception('راجع عدد العينات وأسعار التحاليل');
    }
    final sum = testPrices.values.fold<double>(0, (a, b) => a + b);
    final cents = (total * 100).round();
    final rows = <LabSamplePlan>[];
    final width = individuals >= 100 ? 3 : 2;
    for (var h = 0; h < individuals; h++) {
      final headLabel = individuals == 1
          ? barcode
          : '$barcode-${(h + 1).toString().padLeft(width, '0')}';
      final headCents =
          cents ~/ individuals + (h < cents % individuals ? 1 : 0);
      var index = 0;
      var cumulative = 0.0;
      var allocated = 0;
      for (final test in testPrices.entries) {
        index++;
        cumulative += test.value;
        final through = index == testPrices.length
            ? headCents
            : (headCents *
                      (sum == 0 ? index / testPrices.length : cumulative / sum))
                  .round();
        final label = testPrices.length == 1 ? headLabel : '$headLabel-T$index';
        rows.add(
          LabSamplePlan(h + 1, test.key, label, (through - allocated) / 100),
        );
        allocated = through;
      }
    }
    return rows;
  }
}
