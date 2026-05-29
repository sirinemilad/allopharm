import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/auth_text_field.dart';
import '../models/user_model.dart';
import '../services/auth_store_service.dart';

class RegisterView extends StatefulWidget {
  final VoidCallback onToggle;

  const RegisterView({super.key, required this.onToggle});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  UserRole _selectedRole = UserRole.patient;
  bool _isLoading = false;
  final AuthStoreService _authStoreService = AuthStoreService();

  Future<void> _register() async {
    // Basic Validation
    if (_nameController.text.trim().isEmpty || 
        _phoneController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 1. Create Firebase User
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final uid = userCredential.user!.uid;
      final nameParts = _nameController.text.trim().split(' ');
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      // 2. Create User Model
      final userModel = UserModel(
        uid: uid,
        firstName: firstName,
        lastName: lastName,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _selectedRole,
        createdAt: DateTime.now(),
      );

      // 3. Save to Firestore
      await _authStoreService.saveUser(userModel);

      // 4. Create Pharmacy record if Pharmacist
      if (_selectedRole == UserRole.pharmacist) {
        await FirebaseFirestore.instance.collection('pharmacies').add({
          'name': 'Pharmacie ${userModel.firstName} ${userModel.lastName}',
          'ownerId': uid,
          'phone': userModel.phone,
          'email': userModel.email,
          'address': 'Adresse à compléter',
          'city': 'Ville',
          'latitude': 36.8, // Default Tunis
          'longitude': 10.1,
          'isOpen': true,
          'isOnDuty': false,
          'openingTime': '08:00',
          'closingTime': '20:00',
          'services': [],
          'validatedByAdmin': false,
          'createdAt': Timestamp.now(),
        });
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Une erreur est survenue';
      if (e.code == 'email-already-in-use') message = 'Cet email est déjà utilisé';
      if (e.code == 'weak-password') message = 'Le mot de passe est trop faible';
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Illustration / Medical Icon
          Center(
            child: Stack(
              children: [
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_add_outlined, size: 50, color: Theme.of(context).primaryColor),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle, size: 24, color: Theme.of(context).primaryColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          const Text(
            'Créer un compte',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1C1E),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Inscrivez-vous pour commencer votre parcours santé avec AlloPharm.',
            style: TextStyle(fontSize: 15, color: Color(0xFF44474E)),
          ),
          const SizedBox(height: 32),

          // Role Selection - Simple & Visual
          const Text(
            'Choisissez votre profil :',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildRoleCard(
                  role: UserRole.patient,
                  title: 'Patient',
                  description: 'Je cherche des médicaments',
                  icon: Icons.person_search_rounded,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildRoleCard(
                  role: UserRole.pharmacist,
                  title: 'Pharmacien',
                  description: 'Je gère mon officine',
                  icon: Icons.local_pharmacy_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          AuthTextField(
            controller: _nameController,
            label: 'Nom complet',
            hint: 'Ex: Jean Dupont',
            prefixIcon: Icons.person_outline,
          ),
          const SizedBox(height: 20),
          
          AuthTextField(
            controller: _phoneController,
            label: 'Numéro de téléphone',
            hint: '+216 -- --- ---',
            prefixIcon: Icons.phone_android_outlined,
          ),
          const SizedBox(height: 20),
          
          AuthTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'votre@email.com',
            prefixIcon: Icons.email_outlined,
          ),
          const SizedBox(height: 20),
          
          AuthTextField(
            controller: _passwordController,
            label: 'Mot de passe',
            hint: '••••••••',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 20),
          
          AuthTextField(
            controller: _confirmPasswordController,
            label: 'Confirmer le mot de passe',
            hint: '••••••••',
            prefixIcon: Icons.lock_reset_outlined,
            isPassword: true,
          ),
          const SizedBox(height: 32),
          
          const Text(
            'Une vérification par OTP sera nécessaire après l\'inscription.',
            style: TextStyle(fontSize: 12, color: Color(0xFF44474E), fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _register,
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('S\'inscrire'),
            ),
          ),
          const SizedBox(height: 32),
          
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Déjà un compte ?"),
                TextButton(
                  onPressed: widget.onToggle,
                  child: const Text('Se connecter', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required UserRole role,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    final primaryColor = Theme.of(context).primaryColor;

    return InkWell(
      onTap: () => setState(() => _selectedRole = role),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: primaryColor.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? primaryColor : Colors.grey[600],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? primaryColor : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
