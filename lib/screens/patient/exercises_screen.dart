// ============================================================
// ARCHIVO: lib/screens/patient/exercises_screen.dart
// DESCRIPCIÓN: Actividades terapéuticas asignadas por el psicólogo
// MIGRACIÓN: exercises_screen.dart (student) → exercises_screen.dart (patient)
//
// CAMBIOS RESPECTO AL ORIGINAL:
//   · Ejercicios hardcodeados eliminados. Ahora se cargan desde
//     Firestore (colección 'tasks') asignados por el psicólogo.
//   · Los ejercicios de respiración/relajación integrados se mantienen
//     como pantallas de ejecución (BreathingExerciseScreen,
//     RelaxationExerciseScreen) sin cambios visuales.
//   · Sistema de filtrado por 'targetMoods' eliminado: la selección
//     de qué ejercicio corresponde a cada paciente la hace el psicólogo.
//   · Banner dinámico reemplazado por un banner fijo motivacional.
//   · Se añade seguimiento de estado: pending → in_progress → completed.
//   · Al completar un ejercicio se actualiza el documento en Firestore.
//   · Tipos soportados: breathing, relaxation, video, audio,
//     reading, custom. Los tipos que no tienen pantalla propia
//     abren la URL externa con url_launcher.
//   · Diseño visual sin cambios.
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

// ============================================================
// PANTALLA PRINCIPAL: Lista de actividades terapéuticas
// ============================================================
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1A1040), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Actividades terapéuticas',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1040)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Banner motivacional fijo ──────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1040),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Text('🌿', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Estas actividades fueron diseñadas para ti por tu psicólogo. Tómate el tiempo que necesites para cada una.',
                      style: TextStyle(
                          color: Color(0xCCFFFFFF),
                          fontSize: 13,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Sección: Pendientes / En progreso ─────────────
            const _SectionTitle(
              icon: Icons.pending_actions_rounded,
              iconColor: Color(0xFFFAC775),
              label: 'Por completar',
            ),
            const SizedBox(height: 14),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('patientId', isEqualTo: user?.uid)
                  .where('status', whereIn: ['pending', 'in_progress'])
                  .orderBy('dueDate')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ErrorTile(
                    message: '${snapshot.error}',
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingTile();
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const _EmptyTile(
                    emoji: '✅',
                    message: 'No tienes actividades pendientes.',
                  );
                }
                return Column(
                  children: snapshot.data!.docs
                      .map((doc) => _TaskCard(
                            doc: doc,
                            onComplete: () =>
                                _markCompleted(doc.id, context),
                          ))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 24),
            const Divider(color: Color(0xFFE6E5E0), thickness: 1),
            const SizedBox(height: 16),

            // ── Sección: Completadas ───────────────────────────
            const _SectionTitle(
              icon: Icons.check_circle_outline_rounded,
              iconColor: Color(0xFFB7D3C0),
              label: 'Completadas',
            ),
            const SizedBox(height: 14),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tasks')
                  .where('patientId', isEqualTo: user?.uid)
                  .where('status', isEqualTo: 'completed')
                  .orderBy('completedAt', descending: true)
                  .limit(10)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ErrorTile(
                    message: '${snapshot.error}',
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingTile();
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const _EmptyTile(
                    emoji: '📋',
                    message: 'Aún no has completado ninguna actividad.',
                  );
                }
                return Column(
                  children: snapshot.data!.docs
                      .map((doc) => _TaskCard(doc: doc, completed: true))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Marca la tarea como completada en Firestore
  Future<void> _markCompleted(String taskId, BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(taskId)
          .update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
        'reviewed': false,
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al completar: $e'),
            backgroundColor: const Color(0xFFE24B4A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('¡Actividad marcada como completada!'),
          backgroundColor: const Color(0xFFB7D3C0),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

// ============================================================
// WIDGET: Tarjeta de tarea/actividad
// ============================================================
class _TaskCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  final bool completed;
  final VoidCallback? onComplete;

  const _TaskCard({
    required this.doc,
    this.completed = false,
    this.onComplete,
  });

  // Metadatos visuales por tipo de actividad
  static const Map<String, Map<String, dynamic>> _typeMeta = {
    'breathing': {
      'emoji': '🧘',
      'label': 'Respiración',
      'color': Color(0xFFF0EBFF),
      'border': Color(0xFFD4BFFF),
    },
    'relaxation': {
      'emoji': '🌊',
      'label': 'Relajación',
      'color': Color(0xFFE1F5EE),
      'border': Color(0xFF5DCAA5),
    },
    'video': {
      'emoji': '🎬',
      'label': 'Video',
      'color': Color(0xFFFCEBEB),
      'border': Color(0xFFE2A6A6),
    },
    'audio': {
      'emoji': '🎧',
      'label': 'Audio',
      'color': Color(0xFFE6F1FB),
      'border': Color(0xFF85B7EB),
    },
    'reading': {
      'emoji': '📖',
      'label': 'Lectura',
      'color': Color(0xFFFAEEDA),
      'border': Color(0xFFFAC775),
    },
    'custom': {
      'emoji': '📋',
      'label': 'Tarea',
      'color': Color(0xFFF5F4F0),
      'border': Color(0xFFB4B2A9),
    },
  };

  // Ejercicios de respiración predefinidos que se pueden lanzar inline
  static const Map<String, Map<String, dynamic>> _breathingPresets = {
    '4-7-8': {
      'title': 'Respiración 4-7-8',
      'emoji': '🧘',
      'type': 'breathing',
      'phases': [
        {'label': 'Inhala', 'seconds': 4, 'color': Color(0xFF7C5FE6)},
        {'label': 'Sostén', 'seconds': 7, 'color': Color(0xFF534AB7)},
        {'label': 'Exhala', 'seconds': 8, 'color': Color(0xFF1D9E75)},
      ],
    },
    '4-4-4': {
      'title': 'Respiración 4-4-4',
      'emoji': '🌬️',
      'type': 'breathing',
      'phases': [
        {'label': 'Inhala', 'seconds': 4, 'color': Color(0xFF378ADD)},
        {'label': 'Sostén', 'seconds': 4, 'color': Color(0xFF7C5FE6)},
        {'label': 'Exhala', 'seconds': 4, 'color': Color(0xFF1D9E75)},
      ],
    },
    'box': {
      'title': 'Respiración de caja',
      'emoji': '⬛',
      'type': 'breathing',
      'phases': [
        {'label': 'Inhala', 'seconds': 4, 'color': Color(0xFF639922)},
        {'label': 'Sostén', 'seconds': 4, 'color': Color(0xFF3B6D11)},
        {'label': 'Exhala', 'seconds': 4, 'color': Color(0xFF1D9E75)},
        {'label': 'Sostén', 'seconds': 4, 'color': Color(0xFF3B6D11)},
      ],
    },
  };

  // Ejercicios de relajación predefinidos
  static const Map<String, Map<String, dynamic>> _relaxationPresets = {
    '5-4-3-2-1': {
      'title': 'Anclaje Sensorial 5-4-3-2-1',
      'emoji': '🖐️',
      'type': 'relaxation',
      'steps': [
        'Respira profundo e identifica 5 cosas que puedas VER a tu alrededor.',
        'Toca algo cercano. Identifica 4 cosas que puedas SENTIR (texturas, temperatura).',
        'Guarda silencio y concéntrate en 3 cosas que puedas ESCUCHAR.',
        'Intenta percibir 2 cosas que puedas OLER.',
        'Identifica 1 cosa que puedas SABOREAR (o imagina tu sabor favorito).',
        'Termina con una respiración profunda. Estás aquí, estás a salvo.',
      ],
    },
    'muscle': {
      'title': 'Relajación muscular',
      'emoji': '💪',
      'type': 'relaxation',
      'steps': [
        'Siéntate cómodamente y cierra los ojos.',
        'Tensa los pies con fuerza por 5 segundos.',
        'Suéltalos y siente la relajación por 10 segundos.',
        'Sube a las piernas, tensiona 5s y suelta 10s.',
        'Continúa con el abdomen, brazos, hombros y cara.',
        'Termina respirando profundo 3 veces.',
      ],
    },
    'visualization': {
      'title': 'Visualización positiva',
      'emoji': '🌊',
      'type': 'relaxation',
      'steps': [
        'Cierra los ojos y respira profundo 3 veces.',
        'Imagina un lugar que te dé paz: playa, bosque, montaña.',
        'Observa los colores, escucha los sonidos de ese lugar.',
        'Siente el aire, la temperatura, la calma.',
        'Permanece ahí por 2-3 minutos.',
        'Abre los ojos lentamente y sonríe.',
      ],
    },
  };

  Future<void> _openTask(BuildContext context, Map<String, dynamic> data) async {
    final taskId = doc.id;
    final type = data['type'] as String? ?? 'custom';
    final preset = data['preset'] as String?;
    final requiresEvidence = data['evidence'] == true;
    final title = data['title'] as String? ?? 'Actividad';

    // Tipos con pantalla interna de ejecución
    if (type == 'breathing' && preset != null) {
      final exercise = _breathingPresets[preset];
      if (exercise != null) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BreathingExerciseScreen(exercise: exercise),
          ),
        );
        onComplete?.call();
        if (context.mounted && requiresEvidence) {
          await _offerEvidenceUpload(context, taskId, title);
        }
        return;
      }
    }

    if (type == 'relaxation' && preset != null) {
      final exercise = _relaxationPresets[preset];
      if (exercise != null) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RelaxationExerciseScreen(exercise: exercise),
          ),
        );
        onComplete?.call();
        if (context.mounted && requiresEvidence) {
          await _offerEvidenceUpload(context, taskId, title);
        }
        return;
      }
    }

    // Tipos con URL externa (video, audio, reading, custom con url)
    final url = data['url'] as String?;
    if (url != null && url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        onComplete?.call();
        if (context.mounted && requiresEvidence) {
          await _offerEvidenceUpload(context, taskId, title);
        }
        return;
      }
    }

    // Tarea personalizada sin URL: mostrar detalle y marcar completada
    if (context.mounted) {
      await _showCustomTaskDialog(context, data);
    }
  }

  /// Ofrece subir evidencia si no se ha subido aún (no bloqueante)
  Future<void> _offerEvidenceUpload(BuildContext context, String taskId, String title) async {
    final existing = await _evidenceUploaded(taskId);
    if (existing) return;
    if (!context.mounted) return;
    final uploaded = await _uploadEvidenceDialog(context, taskId, title);
    if (uploaded && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Evidencia guardada correctamente'),
          backgroundColor: Color(0xFFB7D3C0),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showCustomTaskDialog(
      BuildContext context, Map<String, dynamic> data) async {
    final taskId = doc.id;
    final requiresEvidence = data['evidence'] == true;
    final title = data['title'] as String? ?? 'Actividad';
    final alreadyHasEvidence = requiresEvidence && await _evidenceUploaded(taskId);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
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
              Text(
                data['description'] as String,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF5A5954),
                    height: 1.5),
              ),
            if (data['notes'] != null) ...[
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
            if (requiresEvidence && !alreadyHasEvidence) ...[
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE6E5E0), thickness: 1),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _offerEvidenceUpload(context, taskId, title);
                    if (context.mounted) {
                      await _showCustomTaskDialog(context, data);
                    }
                  },
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text('Subir evidencia'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1A1040),
                    side: const BorderSide(color: Color(0xFFE0DEDB)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
            if (requiresEvidence && alreadyHasEvidence) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: Color(0xFFB7D3C0)),
                  SizedBox(width: 6),
                  Text('Evidencia subida',
                      style: TextStyle(fontSize: 12, color: Color(0xFF50765D))),
                ],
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
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onComplete?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB7D3C0),
              foregroundColor: const Color(0xFF1A1040),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Marcar completada'),
          ),
        ],
      ),
    );
  }

  /// Retorna true si ya existe al menos una evidencia para esta tarea
  Future<bool> _evidenceUploaded(String taskId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('tasks')
          .doc(taskId)
          .collection('evidences')
          .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking evidence: $e');
      return false;
    }
  }

  /// Muestra bottom sheet para subir evidencia (foto o archivo)
  Future<bool> _uploadEvidenceDialog(
      BuildContext context, String taskId, String title) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _EvidenceUploadSheet(
        taskId: taskId,
        taskTitle: title,
      ),
    );
    return result ?? false;
  }

  String _formatDue(DateTime? due) {
    if (due == null) return '';
    final now = DateTime.now();
    final diff = due.difference(now);
    if (diff.isNegative) return 'Vencida';
    if (diff.inDays == 0) return 'Vence hoy';
    if (diff.inDays == 1) return 'Vence mañana';
    return 'Vence en ${diff.inDays} días';
  }

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final type = data['type'] as String? ?? 'custom';
    final meta = _typeMeta[type] ?? _typeMeta['custom']!;
    final title = data['title'] as String? ?? 'Actividad';
    final description = data['description'] as String? ?? '';
    final dueTs = data['dueDate'] as Timestamp?;
    final due = dueTs?.toDate();
    final dueLabel = _formatDue(due);
    final isOverdue = due != null && due.isBefore(DateTime.now());

    return GestureDetector(
      onTap: completed ? null : () => _openTask(context, data),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: completed
              ? const Color(0xFFF5F4F0)
              : meta['color'] as Color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: completed
                ? const Color(0xFFE0DEDB)
                : meta['border'] as Color,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            // ── Ícono tipo ─────────────────────────────────────
            Text(
              completed ? '✅' : meta['emoji'] as String,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 14),

            // ── Info ───────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tipo badge + título
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: completed
                              ? const Color(0xFFE8E6E0)
                              : Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          meta['label'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: completed
                                ? const Color(0xFF888780)
                                : const Color(0xFF444441),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: completed
                          ? const Color(0xFF888780)
                          : const Color(0xFF1A1040),
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF888780),
                          height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  // Fecha de vencimiento
                  if (dueLabel.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: isOverdue
                              ? const Color(0xFFE24B4A)
                              : const Color(0xFF888780),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dueLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isOverdue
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

            // ── Flecha o check ─────────────────────────────────
            if (!completed)
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: Color(0xFFB4B2A9)),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// WIDGETS AUXILIARES
// ============================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _SectionTitle({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1040)),
        ),
      ],
    );
  }
}

class _LoadingTile extends StatelessWidget {
  const _LoadingTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      margin: const EdgeInsets.only(bottom: 12),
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

class _EmptyTile extends StatelessWidget {
  final String emoji;
  final String message;

  const _EmptyTile({required this.emoji, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Text(
            message,
            style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF888780),
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET: Error de Firestore
// ============================================================
class _ErrorTile extends StatelessWidget {
  final String message;
  const _ErrorTile({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8E8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline,
              size: 24, color: Color(0xFFE24B4A)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFE24B4A),
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET: Bottom sheet de evidencia (texto — compatible plan free)
// ============================================================
class _EvidenceUploadSheet extends StatefulWidget {
  final String taskId;
  final String taskTitle;

  const _EvidenceUploadSheet({
    required this.taskId,
    required this.taskTitle,
  });

  @override
  State<_EvidenceUploadSheet> createState() => _EvidenceUploadSheetState();
}

class _EvidenceUploadSheetState extends State<_EvidenceUploadSheet> {
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final note = _noteController.text.trim();
    if (note.isEmpty) return;

    setState(() => _saving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        if (mounted) Navigator.pop(context, false);
        return;
      }

      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.taskId)
          .collection('evidences')
          .add({
        'patientId': uid,
        'note': note,
        'type': 'text',
        'uploadedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Evidencia guardada correctamente'),
            backgroundColor: Color(0xFFB7D3C0),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: const Color(0xFFE24B4A),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0DEDB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Evidencia de actividad',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1040),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.taskTitle,
              style: const TextStyle(
                  fontSize: 14, color: Color(0xFF888780)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF7C5FE6)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Escribe una breve nota describiendo tu experiencia con esta actividad.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF5A5954), height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Ej: Completé el ejercicio de respiración por 5 minutos y me sentí más tranquilo...',
                hintStyle: const TextStyle(color: Color(0xFFB4B2A9), fontSize: 13),
                filled: true,
                fillColor: const Color(0xFFF5F4F0),
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_saving)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(color: Color(0xFFB7D3C0)),
                ),
              )
            else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB7D3C0),
                    foregroundColor: const Color(0xFF1A1040),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Guardar evidencia',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF888780),
                    ),
                    child: const Text('Saltar'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PANTALLA: Ejercicio de respiración animado (sin cambios)
// ============================================================
class BreathingExerciseScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const BreathingExerciseScreen({super.key, required this.exercise});

  @override
  State<BreathingExerciseScreen> createState() =>
      _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  Timer? _timer;

  int _phaseIndex = 0;
  int _secondsLeft = 0;
  int _cyclesCompleted = 0;
  bool _isRunning = false;

  List<Map<String, dynamic>> get _phases {
    final phases = widget.exercise['phases'];
    if (phases is List) {
      return List<Map<String, dynamic>>.from(phases);
    }
    return [];
  }

  Map<String, dynamic> get _currentPhase => _phases[_phaseIndex];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnim =
        Tween<double>(begin: 0.6, end: 1.0).animate(_animController);
    _secondsLeft = (_currentPhase['seconds'] ?? 4) as int;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _startStop() {
    if (_isRunning) {
      _timer?.cancel();
      _animController.stop();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _runPhase();
    }
  }

  void _runPhase() {
    final phase = _currentPhase;
    final seconds = (phase['seconds'] ?? 4) as int;
    setState(() => _secondsLeft = seconds);

    _animController.duration = Duration(seconds: seconds);
    if (phase['label'] == 'Inhala') {
      _animController.forward(from: 0);
    } else if (phase['label'] == 'Exhala') {
      _animController.reverse(from: 1);
    }

    int count = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      count--;
      if (!mounted) { t.cancel(); return; }
      setState(() => _secondsLeft = count);
      if (count <= 0) { t.cancel(); _nextPhase(); }
    });
  }

  void _nextPhase() {
    if (!mounted) return;
    final nextIndex = (_phaseIndex + 1) % _phases.length;
    setState(() {
      _phaseIndex = nextIndex;
      if (nextIndex == 0) _cyclesCompleted++;
    });
    if (_isRunning) _runPhase();
  }

  void _reset() {
    _timer?.cancel();
    _animController.stop();
    _animController.value = 0.6;
    setState(() {
      _phaseIndex = 0;
      _secondsLeft = (_phases.isNotEmpty ? _phases[0]['seconds'] : 4) as int;
      _cyclesCompleted = 0;
      _isRunning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final phase = _currentPhase;
    final phaseColor = phase['color'] as Color? ?? const Color(0xFF7C5FE6);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1A1040), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.exercise['title'] as String,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1040)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: Color(0xFF888780)),
            onPressed: _reset,
          ),
        ],
      ),
      body: Column(
        children: [
          const Spacer(),
          AnimatedBuilder(
            animation: _scaleAnim,
            builder: (_, __) {
              return Transform.scale(
                scale: _scaleAnim.value,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: phaseColor.withValues(alpha: 0.15),
                    border: Border.all(color: phaseColor, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(phase['label'] as String,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: phaseColor)),
                      const SizedBox(height: 8),
                      Text('$_secondsLeft',
                          style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: phaseColor)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text('Ciclos completados: $_cyclesCompleted',
              style: const TextStyle(
                  fontSize: 14, color: Color(0xFF888780))),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_phases.length, (i) {
              final isActive = i == _phaseIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: isActive ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: isActive
                      ? (_phases[i]['color'] as Color? ?? const Color(0xFF7C5FE6))
                      : const Color(0xFFD3D1C7),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _startStop,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRunning
                      ? const Color(0xFFF5F4F0)
                      : const Color(0xFF7C5FE6),
                  foregroundColor: _isRunning
                      ? const Color(0xFF1A1040)
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  _isRunning ? 'Pausar' : 'Comenzar',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PANTALLA: Ejercicio de relajación paso a paso (sin cambios)
// ============================================================
class RelaxationExerciseScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const RelaxationExerciseScreen({super.key, required this.exercise});

  @override
  State<RelaxationExerciseScreen> createState() =>
      _RelaxationExerciseScreenState();
}

class _RelaxationExerciseScreenState
    extends State<RelaxationExerciseScreen> {
  int _currentStep = 0;

  List<String> get _steps {
    final steps = widget.exercise['steps'];
    if (steps is List) {
      return List<String>.from(steps);
    }
    return [];
  }

  bool get _isLastStep => _currentStep == _steps.length - 1;
  bool get _isCompleted => _currentStep >= _steps.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF1A1040), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.exercise['title'] as String,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1040)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: List.generate(_steps.length, (i) {
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: i <= _currentStep
                          ? const Color(0xFF7C5FE6)
                          : const Color(0xFFE8E6E0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text('Paso ${_currentStep + 1} de ${_steps.length}',
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF888780))),
            const Spacer(),
            Text(widget.exercise['emoji'] as String,
                style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 24),
            if (!_isCompleted)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  _steps[_currentStep],
                  key: ValueKey(_currentStep),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF1A1040),
                      height: 1.5,
                      fontWeight: FontWeight.w500),
                ),
              )
            else
              const Column(
                children: [
                  Text('🎉', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 12),
                  Text('¡Ejercicio completado!',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1040))),
                  SizedBox(height: 8),
                  Text(
                    'Espero que te sientas mejor.\nRecuerda practicar cuando lo necesites.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888780),
                        height: 1.5),
                  ),
                ],
              ),
            const Spacer(),
            if (!_isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => setState(() => _currentStep++),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C5FE6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    _isLastStep ? 'Finalizar' : 'Siguiente paso',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              )
            else
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          setState(() => _currentStep = 0),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF0EBFF),
                        foregroundColor: const Color(0xFF7C5FE6),
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Repetir ejercicio',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C5FE6),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Volver a actividades',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}