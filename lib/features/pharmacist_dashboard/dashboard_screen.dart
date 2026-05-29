import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/bloc/auth_bloc.dart';
import '../auth/bloc/auth_event.dart';
import '../pharmacy/services/pharmacy_service.dart';
import '../pharmacy/models/pharmacy_model.dart';
import '../prescription/services/prescription_service.dart';
import '../prescription/models/prescription_model.dart';
import 'package:go_router/go_router.dart';

class PharmacistDashboard extends StatefulWidget {
  const PharmacistDashboard({super.key});

  @override
  State<PharmacistDashboard> createState() => _PharmacistDashboardState();
}

class _PharmacistDashboardState extends State<PharmacistDashboard> {
  final PharmacyService _pharmacyService = PharmacyService();
  PharmacyModel? _myPharmacy;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPharmacyData();
  }

  Future<void> _loadPharmacyData() async {
    final user = context.read<AuthBloc>().state.user;
    if (user != null) {
      final pharmacy = await _pharmacyService.getPharmacyByOwnerId(user.uid);
      if (mounted) {
        setState(() {
          _myPharmacy = pharmacy;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleStatus({bool? isOpen, bool? isOnDuty}) async {
    if (_myPharmacy == null) return;

    final newOpen = isOpen ?? _myPharmacy!.isOpen;
    final newOnDuty = isOnDuty ?? _myPharmacy!.isOnDuty;

    final updatedPharmacy = _myPharmacy!.copyWith(
      isOpen: newOpen,
      isOnDuty: newOnDuty,
    );

    try {
      await _pharmacyService.updatePharmacy(updatedPharmacy);
      if (mounted) {
        setState(() {
          _myPharmacy = updatedPharmacy;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors de la mise à jour du statut')),
      );
    }
  }

  Future<void> _createInitialPharmacy() async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final docRef = await FirebaseFirestore.instance.collection('pharmacies').add({
        'name': 'Pharmacie ${user.firstName} ${user.lastName}',
        'ownerId': user.uid,
        'phone': user.phone,
        'email': user.email,
        'address': 'Adresse à compléter',
        'city': 'Ville',
        'latitude': 36.8,
        'longitude': 10.1,
        'isOpen': true,
        'isOnDuty': false,
        'openingTime': '08:00',
        'closingTime': '20:00',
        'services': [],
        'validatedByAdmin': false,
        'createdAt': Timestamp.now(),
      });

      // Reload to see the new pharmacy
      await _loadPharmacyData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil pharmacie créé !')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la création')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_myPharmacy == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(title: const Text('Ma Pharmacie', style: TextStyle(color: Colors.black87)), backgroundColor: Colors.white, elevation: 0),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.storefront_outlined, size: 100, color: Colors.blue.withOpacity(0.2)),
                const SizedBox(height: 24),
                const Text(
                  'Bienvenue, Docteur !',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aucune pharmacie n\'est encore associée à votre compte. Commençons par créer votre profil professionnel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _createInitialPharmacy,
                    icon: const Icon(Icons.add_business_rounded),
                    label: const Text('Créer ma pharmacie'),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(onPressed: _loadPharmacyData, child: const Text('Rafraîchir')),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_myPharmacy!.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
            icon: const Icon(Icons.logout_rounded, color: Colors.black87),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STATUS HERO SECTION
              _buildStatusHero(),
              
              const SizedBox(height: 24),
              

              // WORKLOAD SECTION
              const Text(
                'Travail en cours',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<PrescriptionModel>>(
                stream: PrescriptionService().getPharmacyPrescriptionsStream(_myPharmacy!.id),
                builder: (context, snapshot) {
                  final pendingCount = (snapshot.data ?? [])
                      .where((p) => p.status == PrescriptionStatus.pending || p.status == PrescriptionStatus.preparing)
                      .length;
                  
                  return _buildWorkloadCard(
                    title: 'Ordonnances en attente',
                    count: pendingCount.toString().padLeft(2, '0'),
                    color: Colors.blue,
                    onTap: () => context.push('/pharmacy-orders', extra: _myPharmacy!.id),
                  );
                }
              ),
              
              const SizedBox(height: 24),
              
              // MANAGEMENT SECTION
              const Text(
                'Gestion de l\'officine',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildManagementGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHero() {
    final isOpen = _myPharmacy!.isOpen;
    final isOnDuty = _myPharmacy!.isOnDuty;
    final statusColor = isOpen ? Colors.green : Colors.redAccent;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(isOpen ? Icons.store_rounded : Icons.store_outlined, size: 60, color: statusColor),
          const SizedBox(height: 16),
          Text(
            isOpen ? 'VOTRE PHARMACIE EST OUVERTE' : 'VOTRE PHARMACIE EST FERMÉE',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: statusColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Switch.adaptive(
                value: isOpen,
                activeColor: Colors.green,
                onChanged: (val) => _toggleStatus(isOpen: val),
              ),
              const SizedBox(width: 12),
              const Text('Changer le statut', style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          if (isOpen) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Service de Garde', style: TextStyle(fontWeight: FontWeight.w600)),
                Switch.adaptive(
                  value: isOnDuty,
                  activeColor: Colors.deepPurple,
                  onChanged: (val) => _toggleStatus(isOnDuty: val),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWorkloadCard({
    required String title,
    required String count,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                const Text('Cliquez pour traiter les demandes', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            Text(
              count,
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.3,
      children: [
        _buildGridItem(
          Icons.medication_rounded, 
          'Stock', 
          Colors.teal,
          onTap: () => context.push('/pharmacy-stock'),
        ),
        _buildGridItem(
          Icons.history_rounded, 
          'Historique', 
          Colors.blueGrey,
          onTap: () => context.push('/pharmacy-history', extra: _myPharmacy!.id),
        ),
        _buildGridItem(
          Icons.settings_rounded, 
          'Infos Pharm.', 
          Colors.indigo,
          onTap: () => context.push('/pharmacy-profile', extra: _myPharmacy),
        ),
        _buildGridItem(
          Icons.contact_support_rounded, 
          'Support', 
          Colors.orange,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Support technique: support@allopharm.tn')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGridItem(IconData icon, String label, Color color, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
