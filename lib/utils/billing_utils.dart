// Helper functions untuk billing
class BillingUtils {
  static double bulatkanHarga(double harga) {
    return (harga / 100).round() * 100.0;
  }

  static double hitungTotalSewaOpen(double hargaPerJam, Duration duration) {
    final totalMenit = duration.inMinutes;
    final hargaPerMenit = hargaPerJam / 60;
    final totalRaw = hargaPerMenit * totalMenit;
    return bulatkanHarga(totalRaw);
  }
}

// Model untuk billing calculation result
class BillingResult {
  final double totalSewa;
  final double totalFnB;
  final double subtotal;
  final double diskon;
  final double afterDiskon;
  final double pajak;
  final double grandTotal;

  BillingResult({
    required this.totalSewa,
    required this.totalFnB,
    required this.subtotal,
    required this.diskon,
    required this.afterDiskon,
    required this.pajak,
    required this.grandTotal,
  });

  static BillingResult zero() {
    return BillingResult(
      totalSewa: 0,
      totalFnB: 0,
      subtotal: 0,
      diskon: 0,
      afterDiskon: 0,
      pajak: 0,
      grandTotal: 0,
    );
  }
}