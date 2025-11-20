// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/controller/shift_controller.dart';
import 'package:zoom_cashier/model/shift_model.dart';
import 'package:zoom_cashier/presentation/components/custom_button.dart';
import 'package:zoom_cashier/presentation/components/custom_textfield.dart';

class ShiftPage extends StatefulWidget {
  const ShiftPage({super.key});

  @override
  State<ShiftPage> createState() => _ShiftPageState();
}

class _ShiftPageState extends State<ShiftPage> {
  late final ShiftController _shiftController;
  late final AuthController _authController;
  final TextEditingController _saldoAwalController = TextEditingController();
  JenisShift? _selectedShift;

  @override
  void initState() {
    super.initState();
    // Initialize controllers
    _authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    _shiftController = Get.isRegistered<ShiftController>()
        ? Get.find<ShiftController>()
        : Get.put(ShiftController());

    // TAMBAHKAN INI - Prefill saldo awal dari shift terakhir
    _loadLastShiftBalance();
  }

  @override
  void dispose() {
    _saldoAwalController.dispose();
    super.dispose();
  }

  // TAMBAHKAN METHOD INI
  Future<void> _loadLastShiftBalance() async {
    final userId = _authController.currentUser.value?.id;
    if (userId != null) {
      final lastShift = await _shiftController.getLastClosedShift(userId);
      if (lastShift != null && lastShift.saldoAkhirFisik != null) {
        setState(() {
          _saldoAwalController.text = lastShift.saldoAkhirFisik!
              .toStringAsFixed(0);
        });
        print('💰 Prefilled saldo awal: Rp ${lastShift.saldoAkhirFisik}');
      } else {
        print('ℹ️ No previous shift found, saldo awal empty');
      }
    }
  }

  void _handleBukaShift() {
    // Validate user is logged in
    if (_authController.currentUser.value == null) {
      Get.snackbar(
        'Error',
        'User tidak ditemukan. Silakan login kembali.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      Get.offAllNamed('/login');
      return;
    }

    if (_selectedShift == null) {
      Get.snackbar(
        'Peringatan',
        'Pilih jenis shift terlebih dahulu!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    if (_saldoAwalController.text.isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Masukkan saldo awal terlebih dahulu!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    final saldoAwal = double.tryParse(_saldoAwalController.text);
    if (saldoAwal == null || saldoAwal < 0) {
      Get.snackbar(
        'Error',
        'Saldo awal harus berupa angka yang valid!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    _shiftController.bukaShift(saldoAwal, _selectedShift!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            width: (MediaQuery.of(context).size.width - 200).clamp(300, 600),
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 40),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 246, 246, 255),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                const Text(
                  'Mulai Shift',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Pilih jenis shift dan masukkan saldo awal',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Pilihan Shift
                const Text(
                  'Pilih Jenis Shift',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildShiftOption(
                        context,
                        jenisShift: JenisShift.sore,
                        label: 'Shift Sore',
                        icon: Icons.wb_sunny,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildShiftOption(
                        context,
                        jenisShift: JenisShift.malam,
                        label: 'Shift Malam',
                        icon: Icons.nightlight_round,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Input Saldo Awal
                const Text(
                  'Saldo Awal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  fillColor: Colors.black,
                  controller: _saldoAwalController,
                  keyboardType: TextInputType.number,
                  hintText: 'Masukan Saldo Awal',
                  obscureText: false,
                ),
                const SizedBox(height: 32),

                // Button Buka Shift
                Obx(
                  () => CustomButton(
                    labelText: 'Buka Shift',
                    onPressed: _handleBukaShift,
                    isLoading: _shiftController.isLoading.value,
                    buttonType: ButtonType.filled,
                    backgroundColor: Colors.blue.shade900,
                    textColor: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    animationDuration: const Duration(milliseconds: 300),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShiftOption(
    BuildContext context, {
    required JenisShift jenisShift,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedShift == jenisShift;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedShift = jenisShift;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: isSelected ? color : Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
