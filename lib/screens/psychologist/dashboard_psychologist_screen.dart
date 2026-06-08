// ============================================================
// ARCHIVO: lib/screens/psychologist/dashboard_psychologist.dart
// DESCRIPCIÓN: Dashboard principal del psicólogo
// MIGRACIÓN: Padre→Hijo  ➜  Psicólogo→Paciente
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPsychologist extends StatefulWidget {
  const DashboardPsychologist({super.key});

  @override
  State<DashboardPsychologist> createState() => _DashboardPsychologistState();
}

class _DashboardPsychologistState extends State<DashboardPsychologist> {
  String _psychologistName = 'Psicólogo';
  bool _loading = true;

  // ── Paleta del proyecto ──────────────────────────────────
  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);
  static const Color _bg = Color(0xFFFAFAFA);

  @override
  void initState() {
    super.initState();
    _loadPsychologistData();
  }

  Future<void> _loadPsychologistData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;
    setState(() {
      _psychologistName =
          doc.data()?['displayName'] ?? user.email?.split('@')[0] ?? 'Psicólogo';
      _loading = false;
    });
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/splash');
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Buenos días,';
    if (h < 18) return 'Buenas tardes,';
    return 'Buenas noches,';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _sage))
            : SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── TOPBAR ───────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF888780),
                                  fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Dr. $_psychologistName 🧑‍⚕️',
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _dark,
                                  letterSpacing: -0.5),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _TopBarIcon(
                              icon: Icons.notifications_none_rounded,
                              onTap: () => Navigator.pushNamed(
                                  context, '/psychologist-alerts'),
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

                    const SizedBox(height: 28),

                    // ── RESUMEN DE ESTADÍSTICAS ───────────────────────────
                    _SummaryStrip(psychologistId: user!.uid),

                    const SizedBox(height: 28),

                    // ── ALERTAS PENDIENTES ────────────────────────────────
                    _SectionHeader(
                      title: 'Alertas pendientes',
                      actionLabel: 'Ver todas',
                      onAction: () => Navigator.pushNamed(
                          context, '/psychologist-alerts'),
                    ),
                    const SizedBox(height: 12),
                    _AlertsPreview(psychologistId: user.uid),

                    const SizedBox(height: 28),

                    // ── PACIENTES ACTIVOS ─────────────────────────────────
                    _SectionHeader(
                      title: 'Mis pacientes',
                      actionLabel: 'Ver todos',
                      onAction: () =>
                          Navigator.pushNamed(context, '/patients-list'),
                    ),
                    const SizedBox(height: 12),
                    _PatientsPreview(psychologistId: user.uid),

                    const SizedBox(height: 28),

                    // ── PRÓXIMAS CITAS ────────────────────────────────────
                    _SectionHeader(
                      title: 'Próximas citas',
                      actionLabel: 'Gestionar',
                      onAction: () =>
                          Navigator.pushNamed(context, '/appointments'),
                    ),
                    const SizedBox(height: 12),
                    _AppointmentsPreview(psychologistId: user.uid),

                    const SizedBox(height: 28),

                    // ── ACCIONES RÁPIDAS ──────────────────────────────────
                    const Text(
                      'Acciones rápidas',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _dark,
                          letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 14),
                    _QuickActions(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }
}

// ============================================================
// WIDGET: Franja de estadísticas resumidas
// ============================================================
class _SummaryStrip extends StatelessWidget {
  final String psychologistId;
  const _SummaryStrip({required this.psychologistId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('psychologistId', isEqualTo: psychologistId)
          .where('role', isEqualTo: 'patient')
          .snapshots(),
      builder: (context, patientsSnap) {
        if (patientsSnap.hasError) debugPrint('ERROR users stats: ${patientsSnap.error}');

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('alerts')
              .where('psychologistId', isEqualTo: psychologistId)
              .where('read', isEqualTo: false)
              .snapshots(),
          builder: (context, alertsSnap) {
            if (alertsSnap.hasError) debugPrint('ERROR alerts stats: ${alertsSnap.error}');

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('psychologistId', isEqualTo: psychologistId)
                  .where('status', isEqualTo: 'completed')
                  .where('reviewed', isEqualTo: false)
                  .snapshots(),
              builder: (context, tasksSnap) {
                if (tasksSnap.hasError) debugPrint('ERROR tasks stats: ${tasksSnap.error}');
                final patients = patientsSnap.data?.docs.length ?? 0;
                final alerts = alertsSnap.data?.docs.length ?? 0;
                final pending = tasksSnap.data?.docs.length ?? 0;

                return Row(
                  children: [
                    _StatCard(
                      value: '$patients',
                      label: 'Pacientes\nactivos',
                      emoji: '🧑‍💼',
                      color: const Color(0xFFEAF4EC),
                      flex: 1,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      value: '$alerts',
                      label: 'Alertas\npendientes',
                      emoji: '🔔',
                      color: alerts > 0
                          ? const Color(0xFFFCEBEB)
                          : const Color(0xFFF5F4F0),
                      flex: 1,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      value: '$pending',
                      label: 'Actividades\npor revisar',
                      emoji: '📋',
                      color: const Color(0xFFF0F6FF),
                      flex: 1,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;
  final Color color;
  final int flex;

  const _StatCard({
    required this.value,
    required this.label,
    required this.emoji,
    required this.color,
    required this.flex,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1040),
                  letterSpacing: -0.5),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6E6D66),
                  fontWeight: FontWeight.w500,
                  height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// WIDGET: Preview de alertas (máx. 3)
// ============================================================
class _AlertsPreview extends StatelessWidget {
  final String psychologistId;
  const _AlertsPreview({required this.psychologistId});

  Future<void> _markRead(String id) async {
    await FirebaseFirestore.instance
        .collection('alerts')
        .doc(id)
        .update({'read': true});
  }

  String _timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'Ayer';
    return 'Hace ${diff.inDays} días';
  }

  // Mapeo tipo de alerta → colores + ícono
  static const Map<String, _AlertStyle> _styles = {
    'help_request': _AlertStyle(
      bg: Color(0xFFFCEBEB),
      border: Color(0xFFF09595),
      icon: '🆘',
      label: 'Solicitud de ayuda',
    ),
    'inactivity': _AlertStyle(
      bg: Color(0xFFFAEEDA),
      border: Color(0xFFFAC775),
      icon: '⏳',
      label: 'Inactividad',
    ),
    'task_overdue': _AlertStyle(
      bg: Color(0xFFF0EBFF),
      border: Color(0xFFD4BFFF),
      icon: '📋',
      label: 'Actividad vencida',
    ),
    'critical_emotion': _AlertStyle(
      bg: Color(0xFFFCEBEB),
      border: Color(0xFFE2A6A6),
      icon: '❗',
      label: 'Registro crítico',
    ),
  };

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('alerts')
          .where('psychologistId', isEqualTo: psychologistId)
          .where('read', isEqualTo: false)
          .orderBy('timestamp', descending: true)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        debugPrint('===== FIRESTORE DIAGNOSTIC =====');
        debugPrint('Collection: alerts (preview)');
        debugPrint('State: ${snapshot.connectionState}');
        debugPrint('HasError: ${snapshot.hasError}');
        debugPrint('Error: ${snapshot.error}');
        debugPrint('HasData: ${snapshot.hasData}');
        debugPrint('Docs: ${snapshot.data?.docs.length}');
        debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
        debugPrint('================================');

        if (snapshot.hasError) {
          return _EmptyCard(
            emoji: '⚠️',
            title: 'Error al cargar alertas',
            subtitle: '${snapshot.error}',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingCard();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _EmptyCard(
            emoji: '✅',
            title: 'Sin alertas pendientes',
            subtitle: 'Todo está en orden por ahora.',
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final type = data['type'] ?? 'help_request';
            final style = _styles[type] ?? _styles['help_request']!;
            final ts = data['timestamp'] as Timestamp?;
            final date = ts?.toDate() ?? DateTime.now();

            return GestureDetector(
              onTap: () => _markRead(doc.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: style.border, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: style.bg,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(style.icon,
                            style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: style.bg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  style.label,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF444441)),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _timeAgo(date),
                                style: const TextStyle(
                                    fontSize: 11, color: Color(0xFF888780)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            data['message'] ?? 'El paciente necesita atención.',
                            style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1A1040),
                                fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle_outline_rounded,
                        color: Color(0xFFB4B2A9), size: 20),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// Datos de estilo por tipo de alerta
class _AlertStyle {
  final Color bg;
  final Color border;
  final String icon;
  final String label;
  const _AlertStyle(
      {required this.bg,
      required this.border,
      required this.icon,
      required this.label});
}

// ============================================================
// WIDGET: Preview de pacientes (máx. 4)
// ============================================================
class _PatientsPreview extends StatelessWidget {
  final String psychologistId;
  const _PatientsPreview({required this.psychologistId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('psychologistId', isEqualTo: psychologistId)
          .where('role', isEqualTo: 'patient')
          .limit(4)
          .snapshots(),
      builder: (context, snapshot) {
        debugPrint('===== FIRESTORE DIAGNOSTIC =====');
        debugPrint('Collection: users (preview)');
        debugPrint('State: ${snapshot.connectionState}');
        debugPrint('HasError: ${snapshot.hasError}');
        debugPrint('Error: ${snapshot.error}');
        debugPrint('HasData: ${snapshot.hasData}');
        debugPrint('Docs: ${snapshot.data?.docs.length}');
        debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
        debugPrint('================================');

        if (snapshot.hasError) {
          return _EmptyCard(
            emoji: '⚠️',
            title: 'Error al cargar pacientes',
            subtitle: '${snapshot.error}',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingCard();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _EmptyCard(
            emoji: '🧑‍💼',
            title: 'Sin pacientes vinculados',
            subtitle: 'Comparte tu código de psicólogo para vincular pacientes.',
          );
        }

        final docs = snapshot.data!.docs;

        return Column(
          children: [
            ...docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final name =
                  data['displayName'] ?? data['email']?.split('@')[0] ?? 'Paciente';
              final diagnosis = data['diagnosis'] ?? 'Sin diagnóstico registrado';
              final status = data['treatmentStatus'] ?? 'active';

              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/patient-detail',
                  arguments: {'patientId': doc.id},
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4EC),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFB7D3C0), width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            name.isNotEmpty
                                ? name[0].toUpperCase()
                                : 'P',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1040)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1040)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              diagnosis,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF888780),
                                  fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _StatusBadge(status: status),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 14, color: Color(0xFFB4B2A9)),
                    ],
                  ),
                ),
              );
            }),
            if (docs.length == 4)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, '/patients-list'),
                  child: const Text(
                    'Ver todos los pacientes →',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7C5FE6)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Map<String, Map<String, dynamic>> styles = {
      'active': {'label': 'Activo', 'bg': Color(0xFFEAF4EC), 'text': Color(0xFF2E6B43)},
      'inactive': {'label': 'Inactivo', 'bg': Color(0xFFF5F4F0), 'text': Color(0xFF888780)},
      'discharged': {'label': 'Alta', 'bg': Color(0xFFF0F6FF), 'text': Color(0xFF3A6BA8)},
      'on_hold': {'label': 'En espera', 'bg': Color(0xFFFAEEDA), 'text': Color(0xFF7A4A00)},
    };
    final s = styles[status] ?? styles['active']!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: s['bg'] as Color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        s['label'] as String,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: s['text'] as Color),
      ),
    );
  }
}

// ============================================================
// WIDGET: Preview de próximas citas (máx. 3)
// ============================================================
class _AppointmentsPreview extends StatelessWidget {
  final String psychologistId;
  const _AppointmentsPreview({required this.psychologistId});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('appointments')
          .where('psychologistId', isEqualTo: psychologistId)
          .where('status', isEqualTo: 'scheduled')
          .orderBy('dateTime')
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        debugPrint('===== FIRESTORE DIAGNOSTIC =====');
        debugPrint('Collection: appointments (preview)');
        debugPrint('State: ${snapshot.connectionState}');
        debugPrint('HasError: ${snapshot.hasError}');
        debugPrint('Error: ${snapshot.error}');
        debugPrint('HasData: ${snapshot.hasData}');
        debugPrint('Docs: ${snapshot.data?.docs.length}');
        debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
        debugPrint('================================');

        if (snapshot.hasError) {
          return _EmptyCard(
            emoji: '⚠️',
            title: 'Error al cargar citas',
            subtitle: '${snapshot.error}',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingCard();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _EmptyCard(
            emoji: '📅',
            title: 'Sin citas programadas',
            subtitle: 'Agrega citas desde la sección de agenda.',
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final ts = data['dateTime'] as Timestamp?;
            final dt = ts?.toDate() ?? DateTime.now();
            final isToday = dt.day == now.day &&
                dt.month == now.month &&
                dt.year == now.year;
            final isTomorrow = dt.day == now.day + 1 &&
                dt.month == now.month &&
                dt.year == now.year;

            String dayLabel;
            if (isToday) {
              dayLabel = 'Hoy';
            } else if (isTomorrow) {
              dayLabel = 'Mañana';
            } else {
              dayLabel = '${dt.day}/${dt.month}';
            }

            final hour =
                '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
            final modality = data['modality'] ?? 'presencial';
            final patientName = data['patientName'] ?? 'Paciente';

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isToday
                      ? const Color(0xFFB7D3C0)
                      : const Color(0xFFE8E6E0),
                  width: isToday ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Fecha
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isToday
                          ? const Color(0xFFEAF4EC)
                          : const Color(0xFFF5F4F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isToday
                                ? const Color(0xFF2E6B43)
                                : const Color(0xFF888780),
                          ),
                        ),
                        Text(
                          hour,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isToday
                                ? const Color(0xFF1A1040)
                                : const Color(0xFF5A5954),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patientName,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1040)),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              modality == 'online'
                                  ? Icons.videocam_outlined
                                  : Icons.location_on_outlined,
                              size: 13,
                              color: const Color(0xFF888780),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              modality == 'online' ? 'Videollamada' : 'Presencial',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF888780),
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/appointment-detail',
                      arguments: {'appointmentId': doc.id},
                    ),
                    child: const Icon(Icons.arrow_forward_ios_rounded,
                        size: 14, color: Color(0xFFB4B2A9)),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// ============================================================
// WIDGET: Acciones rápidas del psicólogo
// ============================================================
class _QuickActions extends StatelessWidget {
  final List<Map<String, dynamic>> _items = const [
    {
      'emoji': '📋',
      'title': 'Nueva actividad',
      'subtitle': 'Asignar tarea',
      'color': Color(0xFFF0F6FF),
      'shadow': Color(0xFFD6E6FF),
      'route': '/create-task',
    },
    {
      'emoji': '📅',
      'title': 'Agendar cita',
      'subtitle': 'Nueva sesión',
      'color': Color(0xFFEAF4EC),
      'shadow': Color(0xFFCDE2D4),
      'route': '/appointments',
    },
    {
      'emoji': '🔗',
      'title': 'Vincular paciente',
      'subtitle': 'Mi código',
      'color': Color(0xFFF5F3FF),
      'shadow': Color(0xFFE0D8FF),
      'route': '/psychologist-profile',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemCount: _items.length,
      itemBuilder: (context, i) {
        final item = _items[i];
        return GestureDetector(
          onTap: () {
            final route = item['route'] as String;
            Navigator.pushNamed(context, route);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: item['color'] as Color,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: (item['shadow'] as Color).withValues(alpha: 0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item['emoji'] as String,
                    style: const TextStyle(fontSize: 26)),
                const Spacer(),
                Text(
                  item['title'] as String,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1040),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['subtitle'] as String,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6E6D66),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// WIDGETS AUXILIARES
// ============================================================

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1040),
              letterSpacing: -0.3),
        ),
        GestureDetector(
          onTap: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7C5FE6)),
          ),
        ),
      ],
    );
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

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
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

class _EmptyCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;

  const _EmptyCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1040)),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF888780),
                height: 1.4),
          ),
        ],
      ),
    );
  }
}