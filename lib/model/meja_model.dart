import 'package:flutter/widgets.dart';

class Meja {
  final int? id;
  final String nomorMeja;
  final TipeMeja tipeMeja;
  final StatusMeja status;
  final int tarifMeja;

  Meja({
    this.id,
    required this.nomorMeja,
    required this.tipeMeja,
    required this.status,
    required this.tarifMeja,
  });

  factory Meja.fromJson(Map<String, dynamic> json) => Meja(
    id: json['id'] as int,
    nomorMeja: json['nomor_meja'] as String,
    tipeMeja: json['tipe_meja'] == 'kecil' ? TipeMeja.kecil : TipeMeja.besar,
    status: json['status'] == 'kosong'
        ? StatusMeja.kosong
        : json['status'] == 'sedang_main'
        ? StatusMeja.sedangMain
        : StatusMeja.billingSiap,
    tarifMeja: json['tarif_meja'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nomor_meja': nomorMeja,
      'tipe_meja': tipeMeja == TipeMeja.kecil ? 'kecil' : 'besar',
      'status': status == StatusMeja.kosong
          ? 'kosong'
          : status == StatusMeja.sedangMain
              ? 'sedang_main'
              : 'billing_siap',
      'tarif_meja': tarifMeja,
    };
  }

  //HELPER
  bool get isAvailable => status == StatusMeja.kosong;

  Color get statusColor {
    switch (status) {
      case StatusMeja.kosong:
        return const Color(0xFF4CAF50); // Green
      case StatusMeja.sedangMain:
        return const Color(0xFFFFC107); // Amber
      case StatusMeja.billingSiap:
        return const Color(0xFFF44336); // Red
    }
  }

  String get statusString {
    switch (status) {
      case StatusMeja.kosong:
        return 'Kosong';
      case StatusMeja.sedangMain:
        return 'Dimainkan';
      case StatusMeja.billingSiap:
        return 'Proses Billing';
    }
  }

  String get tipeString {
    return tipeMeja == TipeMeja.besar ? 'Besar' : 'Kecil';
  }
}

enum TipeMeja { kecil, besar }

enum StatusMeja { kosong, sedangMain, billingSiap }
