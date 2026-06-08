// ============================================================
// ARCHIVO: lib/screens/splash_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bridgemind/screens/auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _breathController;

  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _breathAnim;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _breathAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOutSine),
    );

    _fadeController.forward().then((_) => _slideController.forward());
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (!mounted) return;
      final role = doc.data()?['role'] as String?;
      if (role != null) {
        if (role == 'patient') {
          Navigator.pushReplacementNamed(context, '/home-patient');
        } else {
          Navigator.pushReplacementNamed(context, '/dashboard-psychologist');
        }
      }
      // role == null: user doc sin role, mostrar botones
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  void _selectRole(String role) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Ya autenticado pero sin role — actualizar doc y navegar
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'role': role});
      } catch (e) {
        debugPrint('Error guardando role: $e');
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        role == 'patient' ? '/home-patient' : '/dashboard-psychologist',
      );
      return;
    }
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => LoginScreen(role: role),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB7D3C0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // ---- LOGO Y TÍTULOS ----
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: _breathAnim,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1A1040).withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text('🧠', style: TextStyle(fontSize: 42)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Bridge Mind',
                      style: TextStyle(
                        color: Color(0xFF1A1040),
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // ✅ MIGRADO: descripción actualizada al contexto terapéutico
                    const Text(
                      'Plataforma terapéutica segura\npara pacientes y psicólogos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xAA1A1040),
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 3),

              // ---- BOTONES DE ROL ----
              SlideTransition(
                position: _slideAnim,
                child: FadeTransition(
                  opacity: _slideController,
                  child: Column(
                    children: [
                      // ✅ MIGRADO: Soy paciente
                      _RoleButton(
                        emoji: '🧑‍💼',
                        label: 'Soy paciente',
                        isPrimary: true,
                        onTap: () => _selectRole('patient'),
                      ),
                      const SizedBox(height: 14),
                      // ✅ MIGRADO: Soy psicólogo
                      _RoleButton(
                        emoji: '🧑‍⚕️',
                        label: 'Soy psicólogo',
                        isPrimary: false,
                        onTap: () => _selectRole('psychologist'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              FadeTransition(
                opacity: _fadeAnim,
                child: const Text(
                  'Al continuar aceptas los términos de uso',
                  style: TextStyle(
                    color: Color(0x771A1040),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _RoleButton({
    required this.emoji,
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF1A1040) : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF1A1040),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          elevation: isPrimary ? 4 : 0,
          shadowColor: const Color(0xFF1A1040).withValues(alpha: 0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}