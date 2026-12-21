import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  static const Color _red = Color(0xFFC62828);

  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _fill(Map<String, dynamic> user) {
    _firstNameController.text = user['firstName']?.toString() ?? '';
    _lastNameController.text = user['lastName']?.toString() ?? '';
    _emailController.text = user['email']?.toString() ?? '';
    _phoneController.text = user['phone']?.toString() ?? '';
    _addressController.text = user['address']?.toString() ?? '';
    _cityController.text = user['city']?.toString() ?? '';
    _stateController.text = user['state']?.toString() ?? '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final result = await ApiService.getMe();
    if (!mounted) return;

    if (result['success'] == true) {
      _fill(result['data'] as Map<String, dynamic>);
      setState(() => _loading = false);
    } else {
      setState(() {
        _error = result['message']?.toString() ?? 'Erreur';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final result = await ApiService.updateMe({
      'firstName': _firstNameController.text.trim(),
      'lastName': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.replaceAll(' ', ''),
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
    });

    if (!mounted) return;
    setState(() => _saving = false);

    if (result['success'] == true) {
      _fill(result['data'] as Map<String, dynamic>);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informations mises à jour !'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']?.toString() ?? 'Erreur'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? _required(String? v, String message) {
    if (v == null || v.trim().isEmpty) return message;
    return null;
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('Mon compte'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Informations personnelles',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _red,
                  ),
                ),
                const SizedBox(height: 20),
                _field(
                  _firstNameController,
                  'Prénom',
                  Icons.person,
                  validator: (v) => _required(v, 'Veuillez entrer votre prénom'),
                ),
                _field(
                  _lastNameController,
                  'Nom',
                  Icons.person_outline,
                  validator: (v) => _required(v, 'Veuillez entrer votre nom'),
                ),
                _field(
                  _emailController,
                  'Email',
                  Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer votre email';
                    }
                    final emailRegex = RegExp(
                      r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Veuillez entrer un email valide';
                    }
                    return null;
                  },
                ),
                _field(
                  _phoneController,
                  'Téléphone (+216)',
                  Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final phone = value?.replaceAll(' ', '') ?? '';
                    if (!RegExp(r'^[234579]\d{7}$').hasMatch(phone)) {
                      return 'Veuillez entrer un numéro valide (8 chiffres)';
                    }
                    return null;
                  },
                ),
                _field(
                  _addressController,
                  'Adresse',
                  Icons.home,
                  validator: (v) =>
                      _required(v, 'Veuillez entrer votre adresse'),
                ),
                _field(
                  _cityController,
                  'Ville',
                  Icons.location_city,
                  validator: (v) => _required(v, 'Veuillez entrer votre ville'),
                ),
                _field(
                  _stateController,
                  'État / Gouvernorat',
                  Icons.map,
                  validator: (v) => _required(v, 'Veuillez entrer votre état'),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Mettre à jour',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}