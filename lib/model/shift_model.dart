class Shift {
  final int? id;
  final int userId;
  final JenisShift jenisShift;
  final DateTime tanggal; // ✅ ADDED
  final DateTime waktuMulai;
  final DateTime? waktuSelesai;
  final double saldoAwal;
  final double? saldoAkhirFisik;
  final double? totalPenjualanSistem;
  final double? selisihKas;
  final String status;

  Shift({
    this.id,
    required this.userId,
    required this.jenisShift,
    DateTime? tanggal, // ✅ ADDED - optional parameter
    required this.waktuMulai,
    this.waktuSelesai,
    required this.saldoAwal,
    this.saldoAkhirFisik,
    this.totalPenjualanSistem,
    this.selisihKas,
    required this.status,
  }) : tanggal = tanggal ?? DateTime.now(); // ✅ Default to now if not provided

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
    id: json['id'] as int?,
    userId: json['user_id'] as int,
    jenisShift: json['jenis_shift'] == 'sore' ? JenisShift.sore : JenisShift.malam,
    tanggal: DateTime.parse(json['tanggal'] as String), // ✅ ADDED
    waktuMulai: DateTime.parse(json['waktu_mulai'] as String),
    waktuSelesai: json['waktu_selesai'] != null
        ? DateTime.parse(json['waktu_selesai'] as String)
        : null,
    saldoAwal: (json['saldo_awal'] as num).toDouble(),
    saldoAkhirFisik: json['saldo_akhir_fisik'] != null
        ? (json['saldo_akhir_fisik'] as num).toDouble()
        : null,
    totalPenjualanSistem: json['total_penjualan_sistem'] != null
        ? (json['total_penjualan_sistem'] as num).toDouble()
        : null,
    selisihKas: json['selisih_kas'] != null
        ? (json['selisih_kas'] as num).toDouble()
        : null,
    status: json['status'] as String,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jenis_shift': jenisShift == JenisShift.sore ? 'sore' : 'malam',
      'tanggal': tanggal.toIso8601String().split('T')[0], // ✅ ADDED - Format: YYYY-MM-DD
      'waktu_mulai': waktuMulai.toIso8601String(),
      'waktu_selesai': waktuSelesai?.toIso8601String(),
      'saldo_awal': saldoAwal,
      'saldo_akhir_fisik': saldoAkhirFisik,
      'total_penjualan_sistem': totalPenjualanSistem,
      'selisih_kas': selisihKas,
      'status': status,
    };
  }

  // ✅ ADDED - Helper untuk format tanggal
  String get formattedTanggal {
    return '${tanggal.day.toString().padLeft(2, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.year}';
  }
}

enum JenisShift { sore, malam }