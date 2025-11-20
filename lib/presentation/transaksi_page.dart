import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';
import 'package:zoom_cashier/model/tarif_meja.dart';
import 'package:zoom_cashier/presentation/components/custom_card.dart';
import 'package:zoom_cashier/presentation/components/custom_meja_sidebar.dart';

class TransaksiPage extends StatelessWidget {
  const TransaksiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final TransaksiController controller = Get.put(TransaksiController());

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Row(
        children: [
          // Main Content - Grid Meja
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pilih Meja',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Klik meja untuk memulai permainan',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      // Refresh Button
                      IconButton(
                        onPressed: () => controller.loadMejaWithTarif(),
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Refresh',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue[50],
                          foregroundColor: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),

                // Grid Meja
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (controller.allMeja.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.table_restaurant,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada meja tersedia',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tambahkan meja terlebih dahulu',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1,
                      ),
                      itemCount: controller.allMeja.length,
                      itemBuilder: (context, index) {
                        final meja = controller.allMeja[index];
                        final tarif = controller.getTarifForMeja(meja);

                        return Obx(() {
                          final isSelected = controller.selectedMeja.value?.id == meja.id;

                          return AnimatedScale(
                            scale: isSelected ? 0.95 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: CustomMejaCard(
                              meja: meja,
                              tarifMeja: tarif ?? TarifMeja(
                                namaTarif: 'N/A',
                                hargaPerJam: 0,
                                berlakuMulai: '',
                                berlakuSampai: '',
                              ),
                              onTap: () => controller.selectMeja(meja),
                            ),
                          );
                        });
                      },
                    );
                  }),
                ),
              ],
            ),
          ),

          // Sidebar - Setup Meja (conditional)
          Obx(() {
            if (controller.selectedMeja.value != null) {
              return const MejaSidebar();
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}