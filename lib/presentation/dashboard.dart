import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/auth_controller.dart';
import 'package:zoom_cashier/controller/transaksi_controller.dart';
import 'package:zoom_cashier/presentation/components/custom_dialog.dart';
import 'package:zoom_cashier/presentation/detail_transaksi_page.dart';
import 'package:zoom_cashier/presentation/meja_page.dart';
import 'package:zoom_cashier/presentation/produk_page.dart';
import 'package:zoom_cashier/presentation/tarif_page.dart';
import 'package:zoom_cashier/presentation/transaksi_page.dart';

class DashboardKasir extends StatefulWidget {
  const DashboardKasir({super.key});

  @override
  State<DashboardKasir> createState() => _DashboardKasirState();
}

class _DashboardKasirState extends State<DashboardKasir> {
  final RxInt _selectedIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const TransaksiPage(),
      const DetailTransaksi(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(child: Obx(() => pages[_selectedIndex.value])),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .3),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.withValues(alpha: .2),
              border: Border.all(color: Colors.blue, width: 2),
            ),
            child: const Icon(Icons.dashboard, color: Colors.blue, size: 30),
          ),
          Column(
            children: [
              _buildSidebarIcon(icon: Icons.home, label: 'Transaksi', index: 0),
              const SizedBox(height: 20),
              _buildSidebarIcon(icon: Icons.receipt_long, label: 'Detail', index: 1),
            ],
          ),
          Tooltip(
            message: 'Logout',
            child: IconButton(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarIcon({required IconData icon, required String label, required int index}) {
    return Obx(() {
      final isActive = _selectedIndex.value == index;
      return Tooltip(
        message: label,
        child: GestureDetector(
          onTap: () => _selectedIndex.value = index,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: AnimatedScale(
              scale: isActive ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isActive ? Colors.blue.withValues(alpha: .15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: isActive ? Border.all(color: Colors.blue, width: 2) : null,
                ),
                child: Icon(
                  icon,
                  color: isActive ? Colors.blue : Colors.grey[400],
                  size: isActive ? 28 : 24,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  void _handleLogout() {
    Get.dialog(
      CustomDialog(
        title: 'Logout',
        message: 'Apakah anda yakin ingin logout?',
        onConfirm: () async {
          Get.back();

          Get.dialog(
            const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 60,
                        height: 60,
                        child: CircularProgressIndicator(strokeWidth: 5),
                      ),
                      SizedBox(height: 24),
                      Text('Menutup Shift...', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Text('Mohon tunggu sebentar', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ),
            barrierDismissible: false,
          );

          if (Get.isRegistered<TransaksiController>()) {
            Get.delete<TransaksiController>();
          }

          final authController = Get.find<AuthController>();
          await authController.logoutWithShiftClose();

          if (Get.isDialogOpen ?? false) Get.back();
        },
      ),
    );
  }
}

class DashboardManager extends StatefulWidget {
  const DashboardManager({super.key});

  @override
  State<DashboardManager> createState() => _DashboardManagerState();
}

class _DashboardManagerState extends State<DashboardManager> {
  final RxInt _selectedIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ProdukPage(),
      const TarifPage(),
      const MejaPage(),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(child: Obx(() => pages[_selectedIndex.value])),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C2C2C), Color(0xFF1A1A1A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .3),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.orange.withValues(alpha: .2),
              border: Border.all(color: Colors.orange, width: 2),
            ),
            child: const Icon(Icons.admin_panel_settings, color: Colors.orange, size: 30),
          ),
          Column(
            children: [
              _buildSidebarIcon(icon: Icons.inventory, label: 'Produk', index: 0),
              const SizedBox(height: 20),
              _buildSidebarIcon(icon: Icons.price_change, label: 'Tarif', index: 1),
              const SizedBox(height: 20),
              _buildSidebarIcon(icon: Icons.table_bar, label: 'Meja', index: 2),
            ],
          ),
          Tooltip(
            message: 'Logout',
            child: IconButton(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarIcon({required IconData icon, required String label, required int index}) {
    return Obx(() {
      final isActive = _selectedIndex.value == index;
      return Tooltip(
        message: label,
        child: GestureDetector(
          onTap: () => _selectedIndex.value = index,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isActive ? Colors.orange.withValues(alpha: .15) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: isActive ? Border.all(color: Colors.orange, width: 2) : null,
              ),
              child: Icon(
                icon,
                color: isActive ? Colors.orange : Colors.grey[400],
                size: isActive ? 28 : 24,
              ),
            ),
          ),
        ),
      );
    });
  }

  void _handleLogout() {
    Get.dialog(
      CustomDialog(
        title: 'Logout',
        message: 'Apakah anda yakin ingin logout?',
        onConfirm: () {
          Get.back();
          Get.find<AuthController>().logout();
        },
      ),
    );
  }
}