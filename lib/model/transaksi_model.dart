class Transaksi {
  final int? id;
  final int mejaId;
  final int userId;
  final int? shiftId;
  final DateTime waktuMulai;
  final DateTime? waktuSelesai;
  final double totalSewa;
  final double diskon;
  final double pajak;
  final double grandTotal;
  final MetodeBayar metodeBayar;
  final double? nominalBayar;
  final bool isPaket;
  final double? durasiPaket;

  Transaksi({
    this.id,
    required this.mejaId,
    required this.userId,
    this.shiftId,
    required this.waktuMulai,
    this.waktuSelesai,
    required this.totalSewa,
    required this.diskon,
    required this.pajak,
    required this.grandTotal,
    required this.metodeBayar,
    this.nominalBayar,
    this.isPaket = false,
    this.durasiPaket,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    // ← FIX: Safe handling jika kolom belum ada di database
    bool isPaketValue = false;
    double? durasiPaketValue;

    try {
      // Cek apakah key exists dan tidak null
      if (json.containsKey('is_paket') && json['is_paket'] != null) {
        isPaketValue = (json['is_paket'] as int) == 1;
      }
      
      if (json.containsKey('durasi_paket') && json['durasi_paket'] != null) {
        durasiPaketValue = (json['durasi_paket'] as num).toDouble();
      }
    } catch (e) {
      // Jika error parsing, gunakan default value
      print('⚠️ Warning: Error parsing paket fields - $e');
    }

    return Transaksi(
      id: json['id'] as int?,
      mejaId: json['meja_id'] as int,
      userId: json['user_id'] as int,
      shiftId: json['shift_id'] as int?,
      waktuMulai: DateTime.parse(json['waktu_mulai'] as String),
      waktuSelesai: json['waktu_selesai'] != null
          ? DateTime.parse(json['waktu_selesai'] as String)
          : null,
      totalSewa: (json['total_sewa'] as num).toDouble(),
      diskon: (json['diskon'] as num).toDouble(),
      pajak: (json['pajak'] as num).toDouble(),
      grandTotal: (json['grand_total'] as num).toDouble(),
      metodeBayar: json['metode_bayar'] == 'tunai'
          ? MetodeBayar.tunai
          : MetodeBayar.qris,
      nominalBayar: json['nominal_bayar'] != null
          ? (json['nominal_bayar'] as num).toDouble()
          : null,
      isPaket: isPaketValue,
      durasiPaket: durasiPaketValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'meja_id': mejaId,
      'user_id': userId,
      'shift_id': shiftId,
      'waktu_mulai': waktuMulai.toIso8601String(),
      'waktu_selesai': waktuSelesai?.toIso8601String(),
      'total_sewa': totalSewa,
      'diskon': diskon,
      'pajak': pajak,
      'grand_total': grandTotal,
      'metode_bayar': metodeBayar == MetodeBayar.tunai ? 'tunai' : 'qris',
      'nominal_bayar': nominalBayar,
      'is_paket': isPaket ? 1 : 0,
      'durasi_paket': durasiPaket,
    };
  }

  bool get isPaid => nominalBayar != null && nominalBayar! > 0;
  
  bool get isPaketExpired {
    if (!isPaket || waktuSelesai != null || durasiPaket == null) return false;
    final now = DateTime.now();
    final endTime = waktuMulai.add(Duration(hours: durasiPaket!.toInt()));
    return now.isAfter(endTime);
  }
}

enum MetodeBayar { tunai, qris }