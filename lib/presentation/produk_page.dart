import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/produk_controller.dart';

class ProdukPage extends StatelessWidget {
  const ProdukPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProdukController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: Tambah produk dialog
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.allProduk.length,
          itemBuilder: (context, index) {
            final produk = controller.allProduk[index];
            return Card(
              child: ListTile(
                title: Text(produk.namaProduk),
                subtitle: Text('Rp ${produk.harga} • Stok: ${produk.stok}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        // TODO: Edit produk
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        controller.deleteProduk(produk.id!);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}