import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../auth/bloc/auth_bloc.dart';
import '../auth/bloc/auth_event.dart';
import '../pharmacy/models/pharmacy_model.dart';
import '../pharmacy/services/pharmacy_service.dart';
import '../prescription/models/prescription_model.dart';
import '../prescription/services/prescription_service.dart';
import 'widgets/pharmacy_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PharmacyService _pharmacyService = PharmacyService();

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user;
    final firstName = user?.firstName ?? 'Client';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('AlloPharm', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
          ),
          IconButton(
            onPressed: () => context.read<AuthBloc>().add(AuthLogoutRequested()),
            icon: const Icon(Icons.logout_rounded, color: Colors.black87),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<PharmacyModel>>(
        stream: _pharmacyService.getPharmaciesStream(),
        builder: (context, pharmacySnapshot) {
          final pharmacies = pharmacySnapshot.data ?? [];
          final dutyCount = pharmacies.where((p) => p.isOnDuty).length;
          final isLoadingPharmacies = pharmacySnapshot.connectionState == ConnectionState.waiting;

          return StreamBuilder<List<PrescriptionModel>>(
            stream: user != null 
                ? PrescriptionService().getPatientPrescriptionsStream(user.uid)
                : Stream.value([]),
            builder: (context, prescriptionSnapshot) {
              final prescriptions = prescriptionSnapshot.data ?? [];
              final pendingRequests = prescriptions.where((p) => 
                p.status == PrescriptionStatus.pending || 
                p.status == PrescriptionStatus.preparing
              ).length;

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour $firstName, comment pouvons-nous\nvous aider aujourd\'hui ?',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.3),
                      ),
                      const SizedBox(height: 24),
                      
                      // HERO ACTIONS SECTION
                      _buildHeroAction(
                        context,
                        title: 'Pharmacies de Garde',
                        subtitle: dutyCount > 0 
                            ? '$dutyCount pharmacies ouvertes' 
                            : 'Trouvez une pharmacie de garde',
                        icon: Icons.emergency_rounded,
                        color: Colors.redAccent,
                        onTap: () => context.push('/duty-pharmacies'),
                      ),
                      const SizedBox(height: 16),
                      _buildHeroAction(
                        context,
                        title: 'Envoyer une Ordonnance',
                        subtitle: 'Gagnez du temps, envoyez votre photo ici',
                        icon: Icons.add_photo_alternate_rounded,
                        color: Colors.teal,
                        onTap: () => context.push('/send-prescription'),
                      ),
                      const SizedBox(height: 16),
                      _buildHeroAction(
                        context,
                        title: 'Mes Demandes & Suivi',
                        subtitle: pendingRequests > 0 
                            ? '$pendingRequests demandes en cours' 
                            : 'Consultez l\'état de vos commandes',
                        icon: Icons.history_rounded,
                        color: Colors.blueAccent,
                        onTap: () => context.push('/my-requests'),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // NEARBY SECTION
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pharmacies à proximité',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('Voir tout'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      if (isLoadingPharmacies)
                        const Center(child: CircularProgressIndicator())
                      else if (pharmacies.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Text('Aucune pharmacie trouvée.', style: TextStyle(color: Colors.grey)),
                          ),
                        )
                      else
                        // Real list from Firestore
                        ...pharmacies.map((p) => PharmacyCard(
                          pharmacy: p,
                          distance: '${(pharmacies.indexOf(p) + 1.2).toStringAsFixed(1)} km',
                        )),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            }
          );
        }
      ),
    );
  }

  Widget _buildHeroAction(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color.withOpacity(0.9)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.2),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}
