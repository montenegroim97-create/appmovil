// ============================================================
// ARCHIVO: lib/screens/patient/home_patient_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePatientScreen extends StatefulWidget {
  const HomePatientScreen({super.key});

  @override
  State<HomePatientScreen> createState() => _HomePatientScreenState();
}

class _HomePatientScreenState extends State<HomePatientScreen> {
  String _userName = 'Paciente';
  bool _isLoadingEmotion = true;
  Map<String, dynamic>? _todayEmotionData;

  static const Color _sageGreen = Color(0xFFB7D3C0);
  static const Color _darkText = Color(0xFF1A1040);

  // ✅ MIGRADO: acciones del paciente
  final List<Map<String, dynamic>> _actions = [
    {
      'emoji': '💬',
      'title': 'Chat terapéutico',
      'subtitle': 'Habla con tu psicólogo',
      'color': const Color(0xFFF5F3FF),
      'shadow': const Color(0xFFE0D8FF),
      'route': '/chat-therapist',
    },
    {
      'emoji': '📓',
      'title': 'Diario terapéutico',
      'subtitle': 'Escribe tus reflexiones',
      'color': const Color(0xFFF0F6FF),
      'shadow': const Color(0xFFD6E6FF),
      'route': '/diary',
    },
    {
      'emoji': '✅',
      'title': 'Mis actividades',
      'subtitle': 'Tareas asignadas',
      'color': const Color(0xFFEAF4EC),
      'shadow': const Color(0xFFCDE2D4),
      'route': '/tasks',
    },
    {
      'emoji': '🔗',
      'title': 'Recursos',
      'subtitle': 'Material asignado',
      'color': const Color(0xFFFFF8ED),
      'shadow': const Color(0xFFFFE8C4),
      'route': '/resources',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkTodayEmotion();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (!mounted) return;
      setState(() {
        _userName = doc.data()?['displayName'] ??
            user.email?.split('@')[0] ?? 'Paciente';
      });
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  // ✅ MIGRADO: verifica registro emocional del día
  Future<void> _checkTodayEmotion() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoadingEmotion = true);

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    try {
      final doc = await FirebaseFirestore.instance
          .collection('emotion_records')
          .doc('${user.uid}_$dateKey')
          .get();

      if (!mounted) return;

      if (doc.exists) {
        setState(() {
          _todayEmotionData = doc.data();
          _isLoadingEmotion = false;
        });
      } else {
        setState(() => _isLoadingEmotion = false);
        // Redirige al registro emocional manual
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await Navigator.pushNamed(context, '/emotion-record');
          _checkTodayEmotion();
        });
      }
    } catch (e) {
      debugPrint('Error al verificar emoción del día: $e');
      if (mounted) setState(() => _isLoadingEmotion = false);
    }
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

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días,';
    if (hour < 18) return 'Buenas tardes,';
    return 'Buenas noches,';
  }

  // ✅ MIGRADO: tip basado en emoción registrada
  Map<String, String> _getDailyTip(String? emotion) {
    switch (emotion) {
      case 'Tristeza':
      case 'Miedo':
        return {
          'emoji': '🫂',
          'title': 'Un momento para ti',
          'body': 'Está bien no estar bien. Cierra los ojos, respira suavemente por 2 minutos y reconecta contigo.',
        };
      case 'Ansiedad':
      case 'Estrés':
        return {
          'emoji': '🌬️',
          'title': 'Libera la tensión',
          'body': 'Prueba la técnica 4-7-8: Inhala 4s, sostén 7s, exhala 8s. Repite 3 veces.',
        };
      case 'Enojo':
        return {
          'emoji': '🧘',
          'title': 'Recupera tu calma',
          'body': 'Aléjate del estímulo por 5 minutos. Camina despacio y cuenta tus pasos.',
        };
      case 'Alegría':
        return {
          'emoji': '📝',
          'title': 'Práctica de gratitud',
          'body': 'Mantén esta energía. Escribe 3 cosas por las que te sientes agradecido(a) hoy.',
        };
      case 'Calma':
      case 'Tranquilidad':
        return {
          'emoji': '⚡',
          'title': '¡Aprovecha tu estado!',
          'body': 'Estás en un buen momento. Úsalo para avanzar en tus actividades terapéuticas.',
        };
      default:
        return {
          'emoji': '💡',
          'title': 'Consejo del día',
          'body': 'Tómate 5 minutos para respirar profundo. Inhala 4s, sostén 4s, exhala 4s.',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final emotion = _todayEmotionData?['emotion'] as String?;
    final intensity = _todayEmotionData?['intensity'] as int?;
    final dailyTip = _getDailyTip(emotion);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ---- TOPBAR ----
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getGreeting(),
                            style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF888780),
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text('$_userName 👋',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _darkText,
                                letterSpacing: -0.5)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      // ✅ MIGRADO: ruta de perfil
                      _TopBarIcon(
                        icon: Icons.person_outline_rounded,
                        onTap: () => Navigator.pushNamed(
                            context, '/profile-patient'),
                      ),
                      const SizedBox(width: 10),
                      _TopBarIcon(
                        icon: Icons.notifications_none_rounded,
                        onTap: () => Navigator.pushNamed(
                            context, '/appointments-patient'),
                      ),
                      const SizedBox(width: 10),
                      _TopBarIcon(
                        icon: Icons.logout_rounded,
                        onTap: _signOut,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // ---- CARD DE REGISTRO EMOCIONAL ----
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _sageGreen,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: _sageGreen.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: _isLoadingEmotion
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(color: _darkText),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ✅ MIGRADO: título actualizado
                          const Text(
                            'Tu registro emocional de hoy:',
                            style: TextStyle(
                                color: Color(0x991A1040),
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  _emotionEmoji(emotion),
                                  style: const TextStyle(fontSize: 36),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      emotion ?? 'Sin registro',
                                      style: const TextStyle(
                                          color: _darkText,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5),
                                    ),
                                    if (intensity != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Intensidad: $intensity/10',
                                        style: const TextStyle(
                                            color: Color(0xBB1A1040),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Botón para nuevo registro
                              GestureDetector(
                                onTap: () async {
                                  await Navigator.pushNamed(
                                      context, '/emotion-record');
                                  _checkTodayEmotion();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withValues(alpha: 0.3),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: const Text('Actualizar',
                                      style: TextStyle(
                                          color: _darkText,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 24),

              // ---- PRÓXIMA CITA ----
              _UpcomingAppointmentCard(),

              const SizedBox(height: 24),

              // ---- ACCIONES ----
              const Text('¿Qué necesitas hoy?',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _darkText,
                      letterSpacing: -0.3)),
              const SizedBox(height: 16),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.3,
                ),
                itemCount: _actions.length,
                itemBuilder: (context, index) {
                  final action = _actions[index];
                  return GestureDetector(
                    onTap: () {
                      final route = action['route'] as String;
                      Navigator.pushNamed(context, route);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: action['color'] as Color,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: (action['shadow'] as Color)
                                .withValues(alpha: 0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(action['emoji'] as String,
                              style: const TextStyle(fontSize: 26)),
                          const Spacer(),
                          Text(action['title'] as String,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: _darkText,
                                  letterSpacing: -0.3)),
                          const SizedBox(height: 2),
                          Text(action['subtitle'] as String,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6E6D66),
                                  fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 36),

              // ---- RECURSOS ----
              const Text('Recursos de apoyo',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _darkText,
                      letterSpacing: -0.3)),
              const SizedBox(height: 16),

              _ResourceCard(
                emoji: dailyTip['emoji']!,
                title: dailyTip['title']!,
                body: dailyTip['body']!,
                backgroundColor: const Color(0xFFEAF4EC),
              ),

              const SizedBox(height: 12),

              // ---- SOLICITAR AYUDA AL PSICÓLOGO ----
              GestureDetector(
                onTap: () async {
                  await _requestHelp();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6FF),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: const Color(0xFF85B7EB), width: 1),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFF378ADD),
                        radius: 22,
                        child: Icon(Icons.support_agent_rounded,
                            color: Colors.white, size: 22),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Solicitar ayuda',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1040),
                                    letterSpacing: -0.3)),
                            SizedBox(height: 4),
                            Text(
                                'Notifica a tu psicólogo que necesitas apoyo',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF378ADD),
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: Color(0xFF378ADD)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ---- EMERGENCIA 911 ----
              GestureDetector(
                onTap: () async {
                  final uri = Uri(scheme: 'tel', path: '911');
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEBEB),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                        color: const Color(0xFFF09595), width: 1),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFE24B4A),
                        radius: 22,
                        child: Icon(Icons.phone_rounded,
                            color: Colors.white, size: 22),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Llamada de emergencia',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1040),
                                    letterSpacing: -0.3)),
                            SizedBox(height: 4),
                            Text('Toca aquí para llamar al 911',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFFA32D2D),
                                    fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: Color(0xFFE24B4A)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ NUEVO: solicitar ayuda al psicólogo
  Future<void> _requestHelp() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      String? psychId;
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        psychId = userDoc.data()?['psychologistId'] as String?;
      } catch (_) {}

      if (psychId == null || psychId.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'No tienes un psicólogo asignado. Solicita a tu psicólogo tu código de vinculación.'),
            backgroundColor: const Color(0xFFF09595),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }

      await FirebaseFirestore.instance.collection('alerts').add({
        'patientId': user.uid,
        'psychologistId': psychId,
        'type': 'help_request',
        'message': 'El paciente ha solicitado apoyo urgente.',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Tu psicólogo ha sido notificado. Pronto recibirás respuesta.'),
          backgroundColor: const Color(0xFF378ADD),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint('Error enviando solicitud de ayuda: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al enviar solicitud: ${e.toString().replaceAll(RegExp(r'\[.*?\]'), '')}'),
          backgroundColor: const Color(0xFFE24B4A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  String _emotionEmoji(String? emotion) {
    switch (emotion) {
      case 'Alegría': return '😄';
      case 'Tristeza': return '😢';
      case 'Ansiedad': return '😰';
      case 'Enojo': return '😡';
      case 'Miedo': return '😨';
      case 'Calma': return '😌';
      case 'Tranquilidad': return '🧘';
      case 'Estrés': return '😫';
      default: return '😐';
    }
  }
}

class _TopBarIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _TopBarIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: const Color(0xFF1A1040)),
      ),
    );
  }
}

class _UpcomingAppointmentCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('appointments')
          .where('patientId', isEqualTo: user.uid)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.now())
          .orderBy('dateTime')
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final doc = snapshot.data!.docs.first;
        final data = doc.data() as Map<String, dynamic>;
        final dateTs = data['dateTime'] as Timestamp?;
        final date = dateTs?.toDate();
        final status = data['status'] as String? ?? 'pending';
        final modality = data['modality'] as String? ?? '';

        if (date == null) return const SizedBox.shrink();

        final dayNames = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
        final monthNames = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                            'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

        final day = dayNames[date.weekday - 1];
        final dayNum = date.day.toString();
        final month = monthNames[date.month - 1];
        final hour = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

        String statusLabel;
        Color statusColor;
        switch (status) {
          case 'confirmed':
            statusLabel = 'Confirmada';
            statusColor = const Color(0xFF50765D);
            break;
          case 'completed':
            statusLabel = 'Completada';
            statusColor = const Color(0xFF888780);
            break;
          case 'cancelled':
            statusLabel = 'Cancelada';
            statusColor = const Color(0xFFE24B4A);
            break;
          default:
            statusLabel = 'Pendiente';
            statusColor = const Color(0xFFFAC775);
        }

        return GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/appointments-patient'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF85B7EB).withValues(alpha: 0.3), width: 1),
            ),
            child: Row(
              children: [
                // Fecha
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(dayNum,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1040))),
                      Text(month,
                          style: const TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: Color(0xFF888780))),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('📅 Próxima cita',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF378ADD))),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(statusLabel,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: statusColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('$day $dayNum de $month — $hour',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1040))),
                      if (modality.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(modality == 'online' ? '💻 Online' : '🏥 Presencial',
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF888780))),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    size: 20, color: Color(0xFF888780)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String body;
  final Color backgroundColor;

  const _ResourceCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: backgroundColor == Colors.white
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ]
            : [],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1040),
                        letterSpacing: -0.3)),
                const SizedBox(height: 6),
                Text(body,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF5A5954),
                        height: 1.5,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}