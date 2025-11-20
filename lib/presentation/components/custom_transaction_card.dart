import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';

class TransactionCardWidget extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isActive;
  final bool isSelected;
  final VoidCallback onTap;
  final double? hargaPerJam;

  const TransactionCardWidget({
    super.key,
    required this.data,
    required this.isActive,
    required this.isSelected,
    required this.onTap,
    this.hargaPerJam,
  });

  @override
  Widget build(BuildContext context) {
    final transaksi = data['transaksi'] as Transaksi;
    final meja = data['meja'] as Meja;
    
    final duration = isActive
        ? DateTime.now().difference(transaksi.waktuMulai)
        : transaksi.waktuSelesai!.difference(transaksi.waktuMulai);
    
    final isPaket = transaksi.totalSewa > 0;
    
    Duration? sisaWaktu;
    if (isPaket && isActive && hargaPerJam != null) {
      final durasiPaket = transaksi.totalSewa / hargaPerJam!;
      final waktuSelesai = transaksi.waktuMulai.add(Duration(hours: durasiPaket.toInt()));
      sisaWaktu = waktuSelesai.difference(DateTime.now());
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green.shade100 : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isActive ? Icons.play_arrow : Icons.receipt,
                    color: isActive ? Colors.green.shade700 : Colors.orange.shade700,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Meja ${meja.nomorMeja}',
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isPaket ? Colors.purple.shade100 : Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isPaket ? 'PAKET' : 'OPEN',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: isPaket ? Colors.purple.shade700 : Colors.blue.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            isActive
                                ? 'Mulai: ${_formatTime(transaksi.waktuMulai)}'
                                : 'Selesai: ${_formatTime(transaksi.waktuSelesai!)}',
                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.timer, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            'Durasi: ${_formatDuration(duration)}',
                            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      if (isPaket && isActive && sisaWaktu != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.hourglass_bottom,
                              size: 12,
                              color: sisaWaktu.inMinutes < 10 ? Colors.red : Colors.blue[700],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              sisaWaktu.isNegative
                                  ? 'Waktu Habis!'
                                  : 'Sisa: ${_formatDuration(sisaWaktu)}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: sisaWaktu.inMinutes < 10 ? Colors.red : Colors.blue[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (!isActive) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Total: Rp ${transaksi.totalSewa.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}