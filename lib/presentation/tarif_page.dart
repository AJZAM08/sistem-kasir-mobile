import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zoom_cashier/controller/tarif_controller.dart';

class TarifPage extends StatelessWidget {
  const TarifPage({super.key});

 @override
  Widget build(BuildContext context) {
    final controller = Get.find<TarifController>();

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
          itemCount: controller.allTarif.length,
          itemBuilder: (context, index) {
            final tarif = controller.allTarif[index];
            return Card(
              child: ListTile(
                title: Text(tarif.namaTarif),
                subtitle: Text('Harga/Jam : Rp ${tarif.hargaPerJam} • Berlaku Sampai ${tarif.berlakuSampai}'),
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
                        controller.deleteTarif(tarif.id!);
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