import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/tarif_meja.dart';

class CustomMejaCard extends StatelessWidget {
  final Meja meja;
  final TarifMeja tarifMeja;
  final VoidCallback? onTap;
  final bool isSelected; // TAMBAHKAN INI
  
  const CustomMejaCard({
    super.key,
    required this.meja,
    this.onTap,
    required this.tarifMeja,
    this.isSelected = false, // TAMBAHKAN INI
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: meja.isAvailable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? Colors.blue // UBAH INI: border biru jika selected
                : (meja.isAvailable ? Colors.green : Colors.grey),
            width: isSelected ? 3 : 1.5, // UBAH INI: lebih tebal jika selected
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? Colors.blue.withValues(alpha: 0.3) // TAMBAH: shadow biru jika selected
                  : Colors.black12,
              blurRadius: isSelected ? 8 : 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Meja : ${meja.nomorMeja}',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.blue : Colors.black, // UBAH: biru jika selected
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: meja.statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        meja.tipeString,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: meja.statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        meja.statusString,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: meja.statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                  SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${tarifMeja.hargaPerJam.toStringAsFixed(0)}/jam',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}