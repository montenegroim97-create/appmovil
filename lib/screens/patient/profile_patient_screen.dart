// ============================================================
// ARCHIVO: lib/screens/patient/profile_patient_screen.dart
// DESCRIPCIÓN: Perfil del paciente con código de vinculación
// MIGRACIÓN: profile_student_screen.dart → profile_patient_screen.dart
//
// CAMBIOS RESPECTO AL ORIGINAL:
//   · Clase: ProfileStudentScreen → ProfilePatientScreen
//   · Avatar emoji: 🎒 (mochila escolar) → 🧑‍💼 (persona)
//   · Nombre de usuario: fallback 'Estudiante' → 'Paciente'
//   · Colección link_codes: campo 'studentId' → 'patientId'
//   · Textos: "padre o tutor" → "psicólogo"
//   · Instrucciones: flujo padre-hijo → flujo paciente-psicólogo
//   · Se añade sección de información del psicólogo vinculado
//     (nombre + email) consultada desde Firestore.
//   · Se añade botón de cerrar sesión en el perfil.
//   · Diseño visual (paleta, layout) sin cambios.
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePatientScreen extends StatefulWidget {
  const ProfilePatientScreen({super.key});

  @override
  State<ProfilePatientScreen> createState() => _ProfilePatientScreenState();
}

class _ProfilePatientScreenState extends State<ProfilePatientScreen> {
  String _linkCode = '';
  bool _loading = true;

  // Datos del psicólogo vinculado
  String? _psychologistName;
  String? _psychologistEmail;
  bool _loadingPsych = true;

  // ── Paleta heredada ──────────────────────────────────────
  static const Color _sageGreen = Color(0xFFB7D3C0);
  static const Color _darkText = Color(0xFF1A1040);
  static const Color _lightBg = Color(0xFFFAFAFA);
  static const Color _softSage = Color(0xFFEAF4EC);

  @override
  void initState() {
    super.initState();
    _loadOrGenerateCode();
    _loadPsychologistInfo();
  }

  // ── Carga o genera el código de vinculación ──────────────
  Future<void> _loadOrGenerateCode() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      debugPrint('[_loadOrGenerateCode] Step 1: reading user doc');
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      debugPrint('[_loadOrGenerateCode] Step 2: user doc exists=${doc.exists}');

      String? existingCode = doc.data()?['linkCode'];
      debugPrint('[_loadOrGenerateCode] Step 3: existingCode=$existingCode');

      if (existingCode != null && existingCode.isNotEmpty) {
        debugPrint('[_loadOrGenerateCode] Step 4a: checking link_codes/$existingCode');
        final codeDoc = await FirebaseFirestore.instance
            .collection('link_codes')
            .doc(existingCode)
            .get();
        debugPrint('[_loadOrGenerateCode] Step 5a: codeDoc exists=${codeDoc.exists}');
        if (!codeDoc.exists) {
          debugPrint('[_loadOrGenerateCode] Step 6a: recreating link_codes doc');
          await FirebaseFirestore.instance
              .collection('link_codes')
              .doc(existingCode)
              .set({
            'patientId': user.uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
          debugPrint('[_loadOrGenerateCode] Step 7a: recreating done');
        }
      } else {
        debugPrint('[_loadOrGenerateCode] Step 4b: generating new code');
        existingCode = _generateCode(user.uid);
        debugPrint('[_loadOrGenerateCode] Step 5b: newCode=$existingCode');

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'linkCode': existingCode});
        debugPrint('[_loadOrGenerateCode] Step 6b: user doc updated');

        await FirebaseFirestore.instance
            .collection('link_codes')
            .doc(existingCode)
            .set({
          'patientId': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('[_loadOrGenerateCode] Step 7b: link_codes doc created');
      }

      if (!mounted) return;
      debugPrint('[_loadOrGenerateCode] Step 8: setting _linkCode=$existingCode');
      setState(() {
        _linkCode = existingCode!;
        _loading = false;
      });
      debugPrint('[_loadOrGenerateCode] Done');
    } catch (e) {
      debugPrint('[_loadOrGenerateCode] ERROR: $e');
      debugPrint('[_loadOrGenerateCode] Stack: ${StackTrace.current}');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadPsychologistInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final patientDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final psychId = patientDoc.data()?['psychologistId'] as String?;

      if (psychId == null || psychId.isEmpty) {
        if (!mounted) return;
        setState(() => _loadingPsych = false);
        return;
      }

      final psychDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(psychId)
          .get();

      if (!mounted) return;
      setState(() {
        _psychologistName = psychDoc.data()?['displayName'] as String?;
        _psychologistEmail = psychDoc.data()?['email'] as String?;
        _loadingPsych = false;
      });
    } catch (e) {
      debugPrint('Error loading psychologist info: $e');
      if (mounted) setState(() => _loadingPsych = false);
    }
  }

  String _generateCode(String uid) {
    final hash = uid.hashCode.abs();
    return (hash % 900000 + 100000).toString();
  }

  Future<void> _regenerateCode() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loading = true);

    debugPrint('[_regenerateCode] _linkCode=$_linkCode');

    try {
      if (_linkCode.isEmpty) {
        debugPrint('[_regenerateCode] _linkCode is empty, skipping delete');
      } else {
        await FirebaseFirestore.instance
            .collection('link_codes')
            .doc(_linkCode)
            .delete();
        debugPrint('[_regenerateCode] old code deleted');
      }

      final newCode = ((DateTime.now().millisecondsSinceEpoch ~/ 1000) %
                  900000 +
              100000)
          .toString();
      debugPrint('[_regenerateCode] newCode=$newCode');

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'linkCode': newCode});
      debugPrint('[_regenerateCode] user doc updated');

      await FirebaseFirestore.instance
          .collection('link_codes')
          .doc(newCode)
          .set({
        'patientId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('[_regenerateCode] link_codes doc created');

      if (!mounted) return;
      setState(() {
        _linkCode = newCode;
        _loading = false;
      });
      debugPrint('[_regenerateCode] Done');
    } catch (e) {
      debugPrint('[_regenerateCode] ERROR: $e');
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al regenerar: ${e.toString().substring(0, 80)}'),
            backgroundColor: const Color(0xFFA32D2D),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _linkCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Código copiado al portapapeles',
            style: TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: _darkText,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/splash');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _lightBg,
      appBar: AppBar(
        backgroundColor: _lightBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: _darkText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mi perfil',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
              color: _darkText),
        ),
        centerTitle: true,
        actions: [
          // Cerrar sesión desde el perfil
          IconButton(
            icon: const Icon(Icons.logout_rounded,
                color: Color(0xFF888780), size: 22),
            onPressed: _signOut,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── AVATAR ──────────────────────────────────────
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: _softSage,
                      shape: BoxShape.circle,
                      border: Border.all(color: _sageGreen, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: _sageGreen.withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      // emoji migrado: 🎒 → 🧑‍💼
                      child: Text('🧑‍💼', style: TextStyle(fontSize: 40)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.email?.split('@')[0] ?? 'Paciente', // era 'Estudiante'
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                        color: _darkText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF888780)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── PSICÓLOGO VINCULADO ──────────────────────────
            const Text(
              'Mi psicólogo',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                  color: _darkText),
            ),
            const SizedBox(height: 12),

            _loadingPsych
                ? const _LoadingCard()
                : (_psychologistName == null && _psychologistEmail == null)
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAEEDA),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFFAC775), width: 0.5),
                        ),
                        child: const Row(
                          children: [
                            Text('⚠️', style: TextStyle(fontSize: 20)),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Aún no tienes un psicólogo vinculado. Comparte tu código con él para conectarse.',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF633806),
                                    fontWeight: FontWeight.w500,
                                    height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _softSage,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: _sageGreen, width: 1.5),
                              ),
                              child: const Center(
                                child: Text('🧑‍⚕️',
                                    style: TextStyle(fontSize: 22)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _psychologistName ?? 'Psicólogo',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: _darkText),
                                  ),
                                  if (_psychologistEmail != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      _psychologistEmail!,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF888780),
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _softSage,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Vinculado',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2E6B43)),
                              ),
                            ),
                          ],
                        ),
                      ),

            const SizedBox(height: 32),

            // ── TÍTULO CÓDIGO ────────────────────────────────
            const Text(
              'Código de vinculación',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                  color: _darkText),
            ),
            const SizedBox(height: 8),
            // texto migrado: "padre o tutor" → "psicólogo"
            const Text(
              'Comparte este código con tu psicólogo para que pueda vincularse a tu perfil y hacer seguimiento de tu proceso.',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E6D66),
                  height: 1.5,
                  fontWeight: FontWeight.w500),
            ),

            const SizedBox(height: 20),

            // ── CARD DEL CÓDIGO ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'TU CÓDIGO ÚNICO',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Color(0xFF888780)),
                  ),
                  const SizedBox(height: 16),

                  // Dígitos del código
                  _loading
                      ? const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(
                              color: _sageGreen),
                        )
                      : Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children:
                              _linkCode.split('').map((digit) {
                            return Expanded(
                              child: Container(
                                height: 56,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 4),
                                decoration: BoxDecoration(
                                  color: _lightBg,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _sageGreen.withValues(
                                        alpha: 0.6),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    digit,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: _darkText,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 24),

                  // Botones Copiar / Generar otro
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _copyCode,
                          icon: const Icon(Icons.copy_rounded,
                              size: 18),
                          label: const Text('Copiar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkText,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _loading ? null : _regenerateCode,
                          icon: const Icon(Icons.refresh_rounded,
                              size: 18),
                          label: const Text('Generar otro'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _darkText,
                            side: BorderSide(
                                color: _darkText.withValues(
                                    alpha: 0.2),
                                width: 1),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ── INSTRUCCIONES ────────────────────────────────
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '¿Cómo funciona?',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                        color: _darkText),
                  ),
                  const SizedBox(height: 16),
                  // instrucciones migradas al flujo psicólogo-paciente
                  const _Step(
                    number: '1',
                    text:
                        'Comparte tu código de 6 dígitos con tu psicólogo por mensaje o en persona.',
                  ),
                  const SizedBox(height: 8),
                  const _Step(
                    number: '2',
                    text:
                        'Tu psicólogo ingresa el código en su panel de Bridge Mind para vincularse a tu perfil.',
                  ),
                  const SizedBox(height: 8),
                  const _Step(
                    number: '3',
                    text:
                        'Una vez vinculado, podrá asignarte actividades, recursos y hacer seguimiento de tu proceso terapéutico.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET: Tarjeta de carga
// ============================================================
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: CircularProgressIndicator(
            color: Color(0xFFB7D3C0), strokeWidth: 2),
      ),
    );
  }
}

// ============================================================
// WIDGET: Pasos de instrucción (sin cambios visuales)
// ============================================================
class _Step extends StatelessWidget {
  final String number;
  final String text;

  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.only(right: 12, top: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4EC),
            borderRadius: BorderRadius.circular(8),
            border:
                Border.all(color: const Color(0xFFB7D3C0), width: 1),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                  color: Color(0xFF1A1040),
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5A5954),
                height: 1.5),
          ),
        ),
      ],
    );
  }
}