import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../prescription/models/prescription_model.dart';
import '../prescription/services/prescription_service.dart';

class PharmacyHistoryScreen extends StatelessWidget {
  final String pharmacyId;

  const PharmacyHistoryScreen({super.key, required this.pharmacyId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Historique', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<List<PrescriptionModel>>(
        stream: PrescriptionService().getPharmacyPrescriptionsStream(pharmacyId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Filter for history (ready or cancelled)
          final history = (snapshot.data ?? []).where((order) => 
            order.status == PrescriptionStatus.ready || 
            order.status == PrescriptionStatus.cancelled
          ).toList();

          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off_rounded, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('Aucun historique pour le moment.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final order = history[index];
              return _buildHistoryItem(context, order);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, PrescriptionModel order) {
    final statusColor = order.status == PrescriptionStatus.ready ? Colors.green : Colors.red;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.medication_outlined, color: Colors.teal),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(DateFormat('dd MMMM yyyy').format(order.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(
              order.status == PrescriptionStatus.ready ? 'SERVIE' : 'ANNULÉE',
              style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
