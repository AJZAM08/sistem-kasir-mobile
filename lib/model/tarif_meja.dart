class TarifMeja {
  final int? id;
  final String namaTarif;
  final double hargaPerJam;
  final double? hargaPaket;
  final double? minimumWaktu;
  final String berlakuMulai;
  final String berlakuSampai;

  TarifMeja({
    this.id,
    required this.namaTarif,
    required this.hargaPerJam,
    this.hargaPaket,
    this.minimumWaktu,
    required this.berlakuMulai,
    required this.berlakuSampai,
  });

  factory TarifMeja.fromJson(Map<String, dynamic> json) => TarifMeja(
    id: json['id'] as int?,
    namaTarif: json['nama_tarif'] as String,
    hargaPerJam: (json['harga_per_jam'] as num).toDouble(),
    hargaPaket: json['harga_paket'] != null ? (json['harga_paket'] as num).toDouble() : null,
    minimumWaktu: json['minimum_waktu'] != null ? (json['minimum_waktu'] as num).toDouble() : null,
    berlakuMulai: json['berlaku_mulai'] as String,
    berlakuSampai: json['berlaku_sampai'] as String,
  );
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_tarif': namaTarif,
      'harga_per_jam': hargaPerJam,
      'harga_paket': hargaPaket,
      'minimum_waktu': minimumWaktu,
      'berlaku_mulai': berlakuMulai,
      'berlaku_sampai': berlakuSampai,
    };
  }
}
