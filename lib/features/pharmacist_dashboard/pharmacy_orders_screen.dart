import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../prescription/models/prescription_model.dart';
import '../prescription/services/prescription_service.dart';

class PharmacyOrdersScreen extends StatelessWidget {
  final String pharmacyId;

  const PharmacyOrdersScreen({super.key, required this.pharmacyId});

  @override
  Widget build(BuildContext context) {
    final prescriptionService = PrescriptionService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Ordonnances Reçues', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<List<PrescriptionModel>>(
        stream: prescriptionService.getPharmacyPrescriptionsStream(pharmacyId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_turned_in_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('Aucune commande pour le moment.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildOrderCard(context, order);
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, PrescriptionModel order) {
    final prescriptionService = PrescriptionService();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.patientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(DateFormat('dd MMM, HH:mm').format(order.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                _buildStatusChip(order.status),
              ],
            ),
          ),
          
          // Medicine List Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LISTE DES MÉDICAMENTS',
                  style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal.withOpacity(0.1)),
                  ),
                  child: Text(
                    order.note ?? 'Aucun médicament listé',
                    style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
            
          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (order.status == PrescriptionStatus.pending)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => prescriptionService.updateStatus(order.id, PrescriptionStatus.preparing),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text('Préparer'),
                    ),
                  ),
                if (order.status == PrescriptionStatus.preparing)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => prescriptionService.updateStatus(order.id, PrescriptionStatus.ready),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Prête'),
                    ),
                  ),
                const SizedBox(width: 12),
                if (order.status != PrescriptionStatus.ready && order.status != PrescriptionStatus.cancelled)
                  OutlinedButton(
                    onPressed: () => prescriptionService.updateStatus(order.id, PrescriptionStatus.cancelled),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Annuler'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(PrescriptionStatus status) {
    Color color;
    String label;
    switch (status) {
      case PrescriptionStatus.pending: color = Colors.orange; label = 'En attente'; break;
      case PrescriptionStatus.preparing: color = Colors.blue; label = 'Préparation'; break;
      case PrescriptionStatus.ready: color = Colors.green; label = 'Prête'; break;
      case PrescriptionStatus.cancelled: color = Colors.red; label = 'Annulée'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}
