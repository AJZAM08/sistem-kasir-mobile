class DetilTransaksi {
  final int? id;
  final int transaksiId; 
  final int produkId;
  final int kuantitas;
  final double hargaSaatTransaksi; 
  final double subtotal; 

  DetilTransaksi({
    this.id,
    required this.transaksiId,
    required this.produkId,
    required this.kuantitas,
    required this.hargaSaatTransaksi,
    required this.subtotal,
  });

  factory DetilTransaksi.fromJson(Map<String, dynamic> json) => DetilTransaksi(
    id: json['id'] as int?,
    transaksiId: json['transaksi_id'] as int,
    produkId: json['produk_id'] as int,
    kuantitas: json['kuantitas'] as int,
    hargaSaatTransaksi: (json['harga_saat_transaksi'] as num).toDouble(),
    subtotal: (json['subtotal'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaksi_id': transaksiId,
      'produk_id': produkId,
      'kuantitas': kuantitas,
      'harga_saat_transaksi': hargaSaatTransaksi,
      'subtotal': subtotal,
    };
  }
}