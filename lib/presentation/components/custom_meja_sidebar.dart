import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';

class MejaSidebar extends StatefulWidget {
  const MejaSidebar({super.key});

  @override
  State<MejaSidebar> createState() => _MejaSidebarState();
}

class _MejaSidebarState extends State<MejaSidebar> {
  final TransaksiController controller = Get.find<TransaksiController>();
  final TextEditingController _durasiController = TextEditingController();

  // Mode selection
  bool _isPaket = false;
  double _durasiJam = 0;
  double _estimasiHarga = 0;

  @override
  void dispose() {
    _durasiController.dispose();
    super.dispose();
  }

  void _calculateEstimasi() {
    final durasi = double.tryParse(_durasiController.text) ?? 0;
    final tarif = controller.selectedTarif.value;

    if (tarif != null && durasi > 0) {
      setState(() {
        _durasiJam = durasi;
        _estimasiHarga = durasi * tarif.hargaPerJam;
      });
    } else {
      setState(() {
        _durasiJam = 0;
        _estimasiHarga = 0;
      });
    }
  }

  void _handleMulaiMain() {
    final meja = controller.selectedMeja.value;
    final tarif = controller.selectedTarif.value;

    if (meja == null || tarif == null) return;

    // Validasi untuk mode paket
    if (_isPaket) {
      if (_durasiController.text.isEmpty) {
        Get.snackbar(
          'Peringatan',
          'Masukkan durasi paket terlebih dahulu',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      final durasi = double.tryParse(_durasiController.text);
      if (durasi == null || durasi <= 0) {
        Get.snackbar(
          'Error',
          'Durasi harus berupa angka yang valid (lebih dari 0)',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Cek minimum waktu jika ada
      if (tarif.minimumWaktu != null && durasi < tarif.minimumWaktu!) {
        Get.snackbar(
          'Peringatan',
          'Durasi minimal: ${tarif.minimumWaktu} jam',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      // Mulai dengan mode paket
      controller.mulaiMain(
        isPaket: true,
        durasi: durasi,
      );
    } else {
      // Mulai dengan mode open
      controller.mulaiMain(
        isPaket: false,
        durasi: null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final meja = controller.selectedMeja.value;
      final tarif = controller.selectedTarif.value;

      if (meja == null || tarif == null) {
        return const SizedBox.shrink();
      }

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 380,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(-5, 0),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade700, Colors.blue.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meja ${meja.nomorMeja}',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tarif.namaTarif,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: controller.clearSelection,
                    icon: const Icon(Icons.close, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Info Tarif
                    _buildInfoCard(
                      icon: Icons.attach_money,
                      title: 'Harga Per Jam',
                      value: 'Rp ${tarif.hargaPerJam.toStringAsFixed(0)}',
                      color: Colors.green,
                    ),

                    if (tarif.minimumWaktu != null) ...[
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.timer,
                        title: 'Minimum Waktu',
                        value: '${tarif.minimumWaktu} jam',
                        color: Colors.orange,
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Divider
                    const Divider(),
                    const SizedBox(height: 24),

                    // Mode Selection
                    Text(
                      'Pilih Mode Bermain',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Mode Open
                    _buildModeCard(
                      icon: Icons.all_inclusive,
                      title: 'Mode Open',
                      subtitle: 'Durasi bebas, hitung per menit',
                      isSelected: !_isPaket,
                      onTap: () {
                        setState(() {
                          _isPaket = false;
                          _durasiController.clear();
                          _durasiJam = 0;
                          _estimasiHarga = 0;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    // Mode Paket
                    _buildModeCard(
                      icon: Icons.access_time,
                      title: 'Mode Paket',
                      subtitle: 'Tentukan durasi di awal',
                      isSelected: _isPaket,
                      onTap: () {
                        setState(() {
                          _isPaket = true;
                        });
                      },
                    ),

                    // Input Durasi (jika paket)
                    if (_isPaket) ...[
                      const SizedBox(height: 24),
                      Text(
                        'Durasi (Jam)',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _durasiController,
                        keyboardType: TextInputType.number,
                        onChanged: (value) => _calculateEstimasi(),
                        decoration: InputDecoration(
                          hintText: 'Contoh: 2',
                          prefixIcon: const Icon(Icons.timer_outlined),
                          suffixText: 'jam',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.blue.shade700,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                      ),

                      // Preview Harga
                      if (_estimasiHarga > 0) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Harga',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rp ${_estimasiHarga.toStringAsFixed(0)}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade700,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$_durasiJam jam',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 32),

                    // Button Mulai Main
                    Obx(() => ElevatedButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : _handleMulaiMain,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.play_arrow, size: 24),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Mulai Main',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue.shade700 : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blue.shade700
                    : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey[600],
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.blue.shade900
                          : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isSelected
                          ? Colors.blue.shade700
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: Colors.blue.shade700,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}