import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/controller/detail_transaksi_controller.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';
import 'package:zoom_cashier/model/meja_model.dart';
import 'package:zoom_cashier/model/transaksi_model.dart';

// Widget untuk order list
class OrderListSection extends StatelessWidget {
  final DetailTransaksiController controller;

  const OrderListSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.detailItems.isEmpty) {
        return Column(
          children: [
            Icon(Icons.restaurant, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Belum ada F&B',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order List',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...controller.detailItems.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['nama_produk'],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Rp ${(item['harga_saat_transaksi'] as num).toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // NEW: Button +/-
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          final newQty = (item['kuantitas'] as int) - 1;
                          if (newQty > 0) {
                            controller.updateKuantitas(item['id'], newQty);
                          }
                        },
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                        color: Colors.orange,
                      ),
                      Text(
                        '${item['kuantitas']}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {
                          controller.updateKuantitas(
                            item['id'],
                            (item['kuantitas'] as int) + 1,
                          );
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        color: Colors.green,
                      ),
                    ],
                  ),
                  Text(
                    'Rp ${(item['subtotal'] as num).toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () =>
                        controller.removeItemFromTransaction(item['id']),
                    icon: const Icon(Icons.delete, size: 20),
                    color: Colors.red,
                  ),
                ],
              ),
            );
            // ignore: unnecessary_to_list_in_spreads
          }).toList(),
        ],
      );
    });
  }
}

// Widget untuk billing section
class BillingSection extends StatelessWidget {
  final DetailTransaksiController controller;

  const BillingSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final billing = controller.calculateBilling();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Billing',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            if (controller.selectedTransaction.value != null) {
              final data = controller.selectedTransaction.value!;
              final transaksi = data['transaksi'] as Transaksi;
              final meja = data['meja'] as Meja;
              final isActive = transaksi.waktuSelesai == null;

              // Hitung durasi
              final duration = isActive
                  ? DateTime.now().difference(transaksi.waktuMulai)
                  : transaksi.waktuSelesai!.difference(transaksi.waktuMulai);
              final hours = duration.inHours;
              final minutes = duration.inMinutes.remainder(60);

              // Ambil info tarif (perlu import transaksi_controller)
              final tarifInfo = Get.find<TransaksiController>().getTarifForMeja(
                meja,
              );

              return Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Info Meja',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[700],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            meja.tipeMeja.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Durasi',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[700],
                          ),
                        ),
                        Text(
                          '${hours}j ${minutes}m',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    if (tarifInfo != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tarif/Jam',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[700],
                            ),
                          ),
                          Text(
                            'Rp ${tarifInfo.hargaPerJam.toStringAsFixed(0)}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[900],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          _buildRow('Total Sewa', billing.totalSewa),
          _buildRow('Total F&B', billing.totalFnB),
          const Divider(),
          _buildRow('Subtotal', billing.subtotal, bold: true),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Diskon (%)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) =>
                  controller.updateDiskon(double.tryParse(value) ?? 0),
            ),
          ),
          if (controller.diskon.value > 0)
            _buildRow('Diskon', -billing.diskon, color: Colors.red),
          _buildRow('Setelah Diskon', billing.afterDiskon),
          _buildRow('Pajak (10%)', billing.pajak),
          const Divider(thickness: 2),
          _buildRow(
            'GRAND TOTAL',
            billing.grandTotal,
            bold: true,
            size: 18,
            color: Colors.blue.shade700,
          ),
        ],
      );
    });
  }

  Widget _buildRow(
    String label,
    double amount, {
    bool bold = false,
    double size = 14,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: size,
              color: color,
            ),
          ),
          Text(
            'Rp ${amount.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: size,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Widget untuk action buttons
class ActionButtonsSection extends StatelessWidget {
  final DetailTransaksiController controller;
  final bool isActive;
  final VoidCallback onShowPaymentDialog;

  const ActionButtonsSection({
    super.key,
    required this.controller,
    required this.isActive,
    required this.onShowPaymentDialog,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isActive)
          ElevatedButton.icon(
            onPressed: () => controller.stopMeja(),
            icon: const Icon(Icons.stop),
            label: const Text('Stop Meja'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            // Toggle compliment: jika sudah 100%, reset ke 0. Jika belum, set ke 100
            if (controller.diskon.value == 100) {
              controller.updateDiskon(0);
            } else {
              controller.setCompliment();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: controller.diskon.value == 100
                ? Colors.grey[400]
                : Colors.purple[700],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          child: Text(
            controller.diskon.value == 100 ? 'Batal' : 'Compliment',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
        if (!isActive)
          Obx(
            () => ElevatedButton.icon(
              onPressed: controller.isLoading.value
                  ? null
                  : onShowPaymentDialog,
              icon: const Icon(Icons.payment),
              label: const Text('Bayar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
      ],
    );
  }
}
