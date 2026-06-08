import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PatientTasksScreen extends StatelessWidget {
  final String patientId;
  final String patientName;

  const PatientTasksScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  static const Map<String, Map<String, dynamic>> typeMeta = {
    'breathing':  {'emoji': '🧘', 'label': 'Respiración'},
    'relaxation': {'emoji': '🌊', 'label': 'Relajación'},
    'video':      {'emoji': '🎬', 'label': 'Video'},
    'audio':      {'emoji': '🎧', 'label': 'Audio'},
    'reading':    {'emoji': '📖', 'label': 'Lectura'},
    'custom':     {'emoji': '📋', 'label': 'Tarea'},
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1A1040), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(patientName,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1040))),
            const Text('Actividades asignadas',
                style: TextStyle(
                    fontSize: 12, color: Color(0xFF888780))),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('tasks')
            .where('patientId', isEqualTo: patientId)
            .where('psychologistId',
                isEqualTo:
                    FirebaseAuth.instance.currentUser?.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
          debugPrint('Collection: tasks');
          debugPrint('State: ${snapshot.connectionState}');
          debugPrint('HasError: ${snapshot.hasError}');
          debugPrint('Error: ${snapshot.error}');
          debugPrint('HasData: ${snapshot.hasData}');
          debugPrint('Docs: ${snapshot.data?.docs.length}');
          debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
          debugPrint('================================');

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Color(0xFFE24B4A)),
                    const SizedBox(height: 16),
                    const Text('Error de Firestore', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1040))),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF888780))),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFB7D3C0)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Text('📋',
                        style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Sin actividades asignadas',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1040))),
                  const SizedBox(height: 8),
                  const Text(
                    'Las actividades que asignes a este paciente\naparecerán aquí.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888780),
                        height: 1.5),
                  ),
                ],
              ),
            );
          }

          final pending = <QueryDocumentSnapshot>[];
          final completed = <QueryDocumentSnapshot>[];
          for (final doc in snapshot.data!.docs) {
            final status = doc.data() as Map<String, dynamic>;
            if (status['status'] == 'completed') {
              completed.add(doc);
            } else {
              pending.add(doc);
            }
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (pending.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.pending_actions_rounded,
                        size: 18, color: const Color(0xFFFAC775)),
                    const SizedBox(width: 8),
                    const Text('Pendientes',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1040))),
                  ],
                ),
                const SizedBox(height: 12),
                ...pending.map((doc) => _TaskCard(
                      doc: doc,
                      onTap: () => _showDetail(context, doc),
                    )),
                const SizedBox(height: 24),
              ],
              if (completed.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 18, color: const Color(0xFFB7D3C0)),
                    const SizedBox(width: 8),
                    const Text('Completadas',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1040))),
                  ],
                ),
                const SizedBox(height: 12),
                ...completed.map((doc) => _TaskCard(
                      doc: doc,
                      completed: true,
                      onTap: () => _showDetail(context, doc),
                    )),
              ],
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  void _showDetail(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(
          data['title'] as String? ?? 'Actividad',
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1040)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((data['description'] as String? ?? '').isNotEmpty)
              Text(data['description'] as String,
                  style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF5A5954),
                      height: 1.5)),
            if ((data['notes'] as String? ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4EC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  data['notes'] as String,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1A1040),
                      height: 1.4),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar',
                style: TextStyle(color: Color(0xFF888780))),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  final bool completed;
  final VoidCallback onTap;

  const _TaskCard({
    required this.doc,
    this.completed = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final type = data['type'] as String? ?? 'custom';
    final meta = PatientTasksScreen.typeMeta[type] ?? PatientTasksScreen.typeMeta['custom']!;
    final title = data['title'] as String? ?? 'Actividad';
    final dueTs = data['dueDate'] as Timestamp?;
    final due = dueTs?.toDate();
    final isOverdue = due != null && due.isBefore(DateTime.now());

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: completed
              ? const Color(0xFFF5F4F0)
              : Colors.white,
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
            Text(
              completed ? '✅' : meta['emoji'] as String,
              style: const TextStyle(fontSize: 28),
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
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: completed
                              ? const Color(0xFFE8E6E0)
                              : const Color(0xFFEAF4EC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          meta['label'] as String,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF444441)),
                        ),
                      ),
                      if (completed) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4EC),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('Completada',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E6B43))),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: completed
                          ? const Color(0xFF888780)
                          : const Color(0xFF1A1040),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (due != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: isOverdue && !completed
                              ? const Color(0xFFE24B4A)
                              : const Color(0xFF888780),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          completed
                              ? '${due.day}/${due.month}/${due.year}'
                              : (isOverdue ? 'Vencida' : 'Vence ${due.day}/${due.month}'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isOverdue && !completed
                                ? const Color(0xFFE24B4A)
                                : const Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Color(0xFFB4B2A9)),
          ],
        ),
      ),
    );
  }
}
