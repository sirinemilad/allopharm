import 'package:flutter/material.dart';
import '../pharmacy/models/pharmacy_model.dart';
import '../pharmacy/services/pharmacy_service.dart';

class PharmacyProfileScreen extends StatefulWidget {
  final PharmacyModel pharmacy;

  const PharmacyProfileScreen({super.key, required this.pharmacy});

  @override
  State<PharmacyProfileScreen> createState() => _PharmacyProfileScreenState();
}

class _PharmacyProfileScreenState extends State<PharmacyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _openingTimeController;
  late TextEditingController _closingTimeController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pharmacy.name);
    _phoneController = TextEditingController(text: widget.pharmacy.phone);
    _addressController = TextEditingController(text: widget.pharmacy.address);
    _cityController = TextEditingController(text: widget.pharmacy.city);
    _openingTimeController = TextEditingController(text: widget.pharmacy.openingTime);
    _closingTimeController = TextEditingController(text: widget.pharmacy.closingTime);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    
    final updatedPharmacy = PharmacyModel(
      id: widget.pharmacy.id,
      name: _nameController.text.trim(),
      ownerId: widget.pharmacy.ownerId,
      phone: _phoneController.text.trim(),
      email: widget.pharmacy.email,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      latitude: widget.pharmacy.latitude,
      longitude: widget.pharmacy.longitude,
      openingTime: _openingTimeController.text.trim(),
      closingTime: _closingTimeController.text.trim(),
      services: widget.pharmacy.services,
      isOpen: widget.pharmacy.isOpen,
      isOnDuty: widget.pharmacy.isOnDuty,
      validatedByAdmin: widget.pharmacy.validatedByAdmin,
      createdAt: widget.pharmacy.createdAt,
    );

    try {
      await PharmacyService().updatePharmacy(updatedPharmacy);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès !')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la sauvegarde')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Infos Pharmacie', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          _isLoading 
            ? const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
            : TextButton(onPressed: _saveProfile, child: const Text('Enregistrer', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildSectionHeader('Informations Générales'),
            const SizedBox(height: 16),
            _buildTextField(_nameController, 'Nom de l\'officine', Icons.business_rounded),
            const SizedBox(height: 16),
            _buildTextField(_phoneController, 'Téléphone', Icons.phone_rounded, keyboardType: TextInputType.phone),
            
            const SizedBox(height: 32),
            _buildSectionHeader('Localisation'),
            const SizedBox(height: 16),
            _buildTextField(_addressController, 'Adresse', Icons.location_on_rounded),
            const SizedBox(height: 16),
            _buildTextField(_cityController, 'Ville', Icons.location_city_rounded),
            
            const SizedBox(height: 32),
            _buildSectionHeader('Horaires'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField(_openingTimeController, 'Ouverture', Icons.access_time_rounded, hint: '08:00')),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField(_closingTimeController, 'Fermeture', Icons.access_time_filled_rounded, hint: '20:00')),
              ],
            ),
            
            const SizedBox(height: 48),
            const Text(
              'Remarque: Vos modifications seront visibles immédiatement par les patients.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey[400], letterSpacing: 1.2),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, 
    String label, 
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) => (value == null || value.isEmpty) ? 'Requis' : null,
    );
  }
}
