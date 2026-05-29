import 'package:flutter/material.dart';
import '../pharmacy/models/pharmacy_model.dart';
import '../pharmacy/services/pharmacy_service.dart';
import 'widgets/pharmacy_card.dart';

class DutyPharmaciesScreen extends StatelessWidget {
  const DutyPharmaciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PharmacyService pharmacyService = PharmacyService();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Pharmacies de Garde', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<List<PharmacyModel>>(
        stream: pharmacyService.getPharmaciesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allPharmacies = snapshot.data ?? [];
          final dutyPharmacies = allPharmacies.where((p) => p.isOnDuty).toList();

          if (dutyPharmacies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emergency_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucune pharmacie de garde\nrépertoriée pour le moment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: dutyPharmacies.size, // Wait, it's .length in Dart
            itemBuilder: (context, index) {
              final p = dutyPharmacies[index];
              return PharmacyCard(
                pharmacy: p,
                distance: '${index + 2} km', // Mock distance
              );
            },
          );
        },
      ),
    );
  }
}

extension on List {
  int get size => length;
}
