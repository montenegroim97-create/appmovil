// ============================================================
// ARCHIVO: lib/screens/auth/login_screen.dart
// DESCRIPCIÓN: Login y registro para estudiante o padre (Diseño Calmado)
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bridgemind/services/cache_service.dart'; // Ajusta la ruta según tu proyecto

class LoginScreen extends StatefulWidget {
  final String role; // 'student' o 'parent'

  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _isRegister = false; // false = login, true = registro
  String? _errorMessage;

  // Textos según el rol
  String get _roleLabel =>
      widget.role == 'patient' ? 'paciente' : 'psicólogo';
  String get _roleEmoji => widget.role == 'patient' ? '🧑‍💼' : '🧑‍⚕️';

  // Colores del tema calmado
  static const _sageGreen = Color(0xFFB7D3C0); // Verde Salvia principal
  static const _deepSage = Color(0xFF50765D); // Verde oscuro para textos y bordes
  static const _darkBg = Color(0xFF1A1040); // Tu color oscuro para contrastes

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---- LÓGICA DE AUTENTICACIÓN CON CACHE SERVICE ----
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isRegister) {
      await _registerWithEmailAndPassword();
    } else {
      await CacheService.login(
        context: context,
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        setLoading: (val) => setState(() => _isLoading = val),
      );
      
      if (!mounted) return;
    }
  }

  Future<void> _registerWithEmailAndPassword() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final displayName = '$firstName $lastName';

      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'role': widget.role,
        'email': _emailController.text.trim(),
        'firstName': firstName,
        'lastName': lastName,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      if (widget.role == 'patient') {
        Navigator.pushReplacementNamed(context, '/home-patient');
      } else {
        Navigator.pushReplacementNamed(context, '/dashboard-psychologist');
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _errorMessage = _friendlyError(e.code));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No encontramos una cuenta con ese correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta. Intenta de nuevo.';
      case 'email-already-in-use':
        return 'Ese correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      default:
        return 'Ocurrió un error. Intenta de nuevo.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: _darkBg, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---- ENCABEZADO ----
                Text(
                  _isRegister ? 'Crea tu cuenta' : 'Bienvenido de vuelta',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: _darkBg,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_isRegister ? 'Regístrate' : 'Inicia sesión'} como $_roleLabel $_roleEmoji',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF888780),
                  ),
                ),
                const SizedBox(height: 40),

                // ── CAMPOS DE REGISTRO (nombre completo) ──────
                if (_isRegister) ...[
                  // ---- CAMPO NOMBRE ----
                  _buildLabel('Nombre'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _firstNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration('Tu nombre'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Ingresa tu nombre'
                            : null,
                  ),
                  const SizedBox(height: 20),

                  // ---- CAMPO APELLIDO ----
                  _buildLabel('Apellido'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _lastNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration('Tu apellido'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Ingresa tu apellido'
                            : null,
                  ),
                  const SizedBox(height: 20),
                ],

                // ---- CAMPO EMAIL ----
                _buildLabel('Correo electrónico'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration('ejemplo@correo.com'),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Ingresa un correo válido'
                      : null,
                ),
                const SizedBox(height: 20),

                // ---- CAMPO CONTRASEÑA ----
                _buildLabel('Contraseña'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: _inputDecoration('Mínimo 6 caracteres'),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'La contraseña debe tener al menos 6 caracteres'
                      : null,
                ),
                const SizedBox(height: 8),

                // ---- MENSAJE DE ERROR ----
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCEBEB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                          color: Color(0xFFA32D2D), fontSize: 13),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // ---- BOTÓN PRINCIPAL ----
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _sageGreen, // Color verde salvia
                      foregroundColor: _darkBg, // Texto oscuro para contraste
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: _darkBg, strokeWidth: 2),
                          )
                        : Text(
                            _isRegister ? 'Crear cuenta' : 'Iniciar sesión',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // ---- TOGGLE LOGIN / REGISTRO ----
                Center(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _isRegister = !_isRegister;
                      _errorMessage = null;
                    }),
                    child: Text(
                      _isRegister
                          ? '¿Ya tienes cuenta? Inicia sesión'
                          : '¿No tienes cuenta? Regístrate aquí',
                      style: const TextStyle(
                        color: _deepSage, // Un verde más oscuro para que se lea bien
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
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

  // Decoración reutilizable para los campos
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB4B2A9), fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF5F4F0),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _deepSage, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: Color(0xFFE24B4A), width: 1),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF444441)));
  }
}