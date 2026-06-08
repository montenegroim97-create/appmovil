import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/diagnosis_templates.dart';

class PatientDetailScreen extends StatefulWidget {
  final String patientId;

  const PatientDetailScreen({super.key, required this.patientId});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  Map<String, dynamic>? _patientData;
  bool _loading = true;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  @override
  void initState() {
    super.initState();
    _loadPatient();
  }

  Future<void> _loadPatient() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.patientId)
        .get();

    if (!mounted) return;
    setState(() {
      _patientData = doc.data();
      _loading = false;
    });
  }

  Future<void> _editDiagnosis(BuildContext context) async {
    final currentDiagnosis = _patientData?['diagnosis'] as String? ?? '';
    final customController = TextEditingController(text: currentDiagnosis);
    String? selectedDiagnosis;
    bool showCustom = false;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Diagnóstico'),
          content: SizedBox(
            width: double.maxFinite,
            child: showCustom
                ? TextField(
                    controller: customController,
                    maxLines: 4,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Escribe el diagnóstico...',
                      border: OutlineInputBorder(),
                    ),
                  )
                : SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...diagnosisTemplates.map((t) => ActionChip(
                          avatar: Icon(t.icon, size: 18),
                          label: Text(t.name, style: const TextStyle(fontSize: 13)),
                          onPressed: () {
                            selectedDiagnosis = t.name;
                            Navigator.pop(ctx, t.name);
                          },
                        )),
                        ActionChip(
                          avatar: const Icon(Icons.edit, size: 18),
                          label: const Text('Personalizado', style: TextStyle(fontSize: 13)),
                          onPressed: () {
                            setDialogState(() => showCustom = true);
                          },
                        ),
                      ],
                    ),
                  ),
          ),
          actions: showCustom
              ? [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, customController.text),
                    child: const Text('Guardar'),
                  ),
                ]
              : [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancelar'),
                  ),
                ],
        ),
      ),
    );
    if (result != null && mounted) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.patientId)
          .update({'diagnosis': result});
      await _loadPatient();
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _patientData?['displayName'] ??
        _patientData?['email']?.toString().split('@')[0] ??
        'Paciente';
    final diagnosis = _patientData?['diagnosis'] as String? ?? '';
    final goals = _patientData?['treatmentGoals'] as String? ?? '';
    final status = _patientData?['treatmentStatus'] as String? ?? 'active';

    final List<Map<String, dynamic>> sections = [
      {
        'emoji': '💬',
        'title': 'Chat',
        'subtitle': 'Conversar con el paciente',
        'color': const Color(0xFFEAF4EC),
        'route': '/chat-patient',
      },
      {
        'emoji': '📊',
        'title': 'Seguimiento emocional',
        'subtitle': 'Ver evolución y registros',
        'color': const Color(0xFFF0F6FF),
        'route': '/patient-emotions',
      },
      {
        'emoji': '📋',
        'title': 'Asignar actividad',
        'subtitle': 'Crear nueva tarea',
        'color': const Color(0xFFFFF8ED),
        'route': '/create-task',
      },
      {
        'emoji': '📋',
        'title': 'Ver actividades',
        'subtitle': 'Todas las tareas asignadas',
        'color': const Color(0xFFF0F6FF),
        'route': '/patient-tasks',
      },
      {
        'emoji': '📝',
        'title': 'Notas clínicas',
        'subtitle': 'Registrar observaciones',
        'color': const Color(0xFFF5F3FF),
        'route': '/session-notes',
      },
      {
        'emoji': '📅',
        'title': 'Agendar cita',
        'subtitle': 'Nueva sesión',
        'color': const Color(0xFFFFF8ED),
        'route': '/appointments',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: _dark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          name,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _dark),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _sage))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _sage,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _sage.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              name.isNotEmpty
                                  ? name[0].toUpperCase()
                                  : 'P',
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _dark),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: _dark),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white
                                      .withValues(alpha: 0.3),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _statusLabel(status),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _dark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text('Diagnóstico',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _dark)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _editDiagnosis(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _sage.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Editar',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _dark)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _editDiagnosis(context),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        diagnosis.isNotEmpty ? diagnosis : 'Sin diagnóstico. Toca para agregar.',
                        style: TextStyle(
                            fontSize: 14,
                            color: diagnosis.isNotEmpty
                                ? const Color(0xFF5A5954)
                                : const Color(0xFFB4B2A9),
                            height: 1.5),
                      ),
                    ),
                  ),

                  if (goals.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Objetivos terapéuticos',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _dark)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        goals,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF5A5954),
                            height: 1.5),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),
                  const Text('Acciones',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _dark)),
                  const SizedBox(height: 14),

                  ...sections.map((item) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          item['route'] as String,
                          arguments: {
                            'patientId': widget.patientId,
                            'patientName': name,
                          },
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: item['color'] as Color,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Text(item['emoji'] as String,
                                style:
                                    const TextStyle(fontSize: 26)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title'] as String,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: _dark),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['subtitle'] as String,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6E6D66),
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: Color(0xFFB4B2A9)),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'inactive':
        return 'Inactivo';
      case 'discharged':
        return 'Alta';
      case 'on_hold':
        return 'En espera';
      default:
        return 'Activo';
    }
  }
}
