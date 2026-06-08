import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/activity_templates.dart';

class CreateTaskScreen extends StatefulWidget {
  final String? initialPatientId;
  final String? initialPatientName;

  const CreateTaskScreen({
    super.key,
    this.initialPatientId,
    this.initialPatientName,
  });

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedPatientId;
  String _selectedType = 'breathing';
  String? _selectedPreset;
  bool _isSaving = false;
  DateTime? _dueDate;
  bool _requiresEvidence = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPatientId != null) {
      _selectedPatientId = widget.initialPatientId;
    }
  }

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  final List<Map<String, String>> _types = [
    {'value': 'breathing', 'label': 'Respiración', 'emoji': '🧘'},
    {'value': 'relaxation', 'label': 'Relajación', 'emoji': '🌊'},
    {'value': 'video', 'label': 'Video', 'emoji': '🎬'},
    {'value': 'audio', 'label': 'Audio', 'emoji': '🎧'},
    {'value': 'reading', 'label': 'Lectura', 'emoji': '📖'},
    {'value': 'custom', 'label': 'Personalizada', 'emoji': '📋'},
  ];

  final Map<String, List<Map<String, String>>> _presets = {
    'breathing': [
      {'value': '4-7-8', 'label': 'Respiración 4-7-8'},
      {'value': '4-4-4', 'label': 'Respiración 4-4-4'},
      {'value': 'box', 'label': 'Respiración de caja'},
    ],
    'relaxation': [
      {'value': '5-4-3-2-1', 'label': 'Anclaje sensorial 5-4-3-2-1'},
      {'value': 'muscle', 'label': 'Relajación muscular'},
      {'value': 'visualization', 'label': 'Visualización positiva'},
    ],
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatientId == null || _selectedPatientId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona un paciente'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final taskData = {
      'patientId': _selectedPatientId,
      'psychologistId': user.uid,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'type': _selectedType,
      'url': _urlController.text.trim(),
      'notes': _notesController.text.trim(),
      'status': 'pending',
      'evidence': _requiresEvidence,
      'dueDate': _dueDate != null
          ? Timestamp.fromDate(_dueDate!)
          : null,
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (_selectedPreset != null) {
      taskData['preset'] = _selectedPreset;
    }

    await FirebaseFirestore.instance
        .collection('tasks')
        .add(taskData);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Actividad asignada correctamente'),
        backgroundColor: _sage,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  void _pickTemplate() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        expand: false,
        builder: (ctx, scrollController) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Row(
                children: [
                  const Text('Plantillas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _dark)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text('Selecciona una actividad predefinida', style: TextStyle(fontSize: 13, color: Color(0xFF888780))),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: activityTemplates.length,
                itemBuilder: (ctx, i) {
                  final t = activityTemplates[i];
                  final typeLabel = _types.firstWhere((x) => x['value'] == t.type, orElse: () => {'label': t.type})['label']!;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text('$typeLabel · ${t.description.length > 60 ? '${t.description.substring(0, 60)}...' : t.description}', style: const TextStyle(fontSize: 12)),
                      trailing: const Icon(Icons.add_circle_outline, color: _dark),
                      onTap: () {
                        setState(() {
                          _titleController.text = t.title;
                          _descriptionController.text = t.description;
                          _selectedType = t.type;
                          _selectedPreset = t.preset;
                          _urlController.text = t.url ?? '';
                          _requiresEvidence = t.evidence;
                        });
                        Navigator.pop(ctx);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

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
              color: _dark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Nueva actividad',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _dark)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Selecciona el paciente',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF444441))),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('psychologistId', isEqualTo: user?.uid)
                    .where('role', isEqualTo: 'patient')
                    .snapshots(),
                builder: (context, snapshot) {
                  debugPrint('===== FIRESTORE DIAGNOSTIC =====');
                  debugPrint('Collection: users (task creation)');
                  debugPrint('State: ${snapshot.connectionState}');
                  debugPrint('HasError: ${snapshot.hasError}');
                  debugPrint('Error: ${snapshot.error}');
                  debugPrint('HasData: ${snapshot.hasData}');
                  debugPrint('Docs: ${snapshot.data?.docs.length}');
                  debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
                  debugPrint('================================');

                  if (snapshot.hasError) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Error al cargar pacientes: ${snapshot.error}',
                              style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final patients = snapshot.data?.docs ?? [];
                  return DropdownButtonFormField<String>(
                    initialValue: _selectedPatientId,
                    hint: Text(
                      _selectedPatientId != null && widget.initialPatientName != null
                          ? widget.initialPatientName!
                          : 'Elige un paciente',
                      style: const TextStyle(fontSize: 14),
                    ),
                    items: patients.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = data['displayName'] ??
                          data['email']?.toString().split('@')[0] ??
                          'Paciente';
                      return DropdownMenuItem(
                        value: doc.id,
                        child: Text(name,
                            style:
                                const TextStyle(color: _dark)),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setState(() => _selectedPatientId = v),
                    decoration: _inputDecoration(),
                  );
                },
              ),

              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _pickTemplate,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Desde plantilla',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _dark,
                    side: BorderSide(color: _sage.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Text('Título', style: _labelStyle()),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration('Nombre de la actividad'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),

              const SizedBox(height: 20),
              Text('Descripción', style: _labelStyle()),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration:
                    _inputDecoration('Describe la actividad...'),
              ),

              const SizedBox(height: 20),
              Text('Tipo de actividad', style: _labelStyle()),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _types.map((t) {
                  final selected = _selectedType == t['value'];
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedType = t['value']!;
                      _selectedPreset = null;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? _sage : const Color(0xFFF5F4F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF50765D)
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        '${t['emoji']} ${t['label']}',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? _dark
                                : const Color(0xFF6E6D66)),
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (_presets.containsKey(_selectedType)) ...[
                const SizedBox(height: 20),
                Text('Ejercicio predefinido',
                    style: _labelStyle()),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      _presets[_selectedType]!.map((p) {
                    final selected =
                        _selectedPreset == p['value'];
                    return GestureDetector(
                      onTap: () => setState(
                          () => _selectedPreset = p['value']),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF1A1040)
                              : const Color(0xFFF5F4F0),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Text(
                          p['label']!,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : _dark),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              if (_selectedType == 'video' ||
                  _selectedType == 'audio' ||
                  _selectedType == 'reading' ||
                  _selectedType == 'custom') ...[
                const SizedBox(height: 20),
                Text('URL (opcional)', style: _labelStyle()),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _urlController,
                  decoration: _inputDecoration(
                      'https://...'),
                  keyboardType: TextInputType.url,
                ),
              ],

              const SizedBox(height: 20),
              Text('Notas internas', style: _labelStyle()),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: _inputDecoration(
                    'Notas solo visibles para ti...'),
              ),

              const SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fecha límite', style: _labelStyle()),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F4F0),
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 16,
                              color: Color(0xFF888780)),
                          const SizedBox(width: 8),
                          Text(
                            _dueDate != null
                                ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                                : 'Seleccionar fecha',
                            style: TextStyle(
                                fontSize: 14,
                                color: _dueDate != null
                                    ? _dark
                                    : const Color(
                                        0xFFB4B2A9)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Requerir evidencia',
                      style: _labelStyle()),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F4F0),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Switch(
                        value: _requiresEvidence,
                        activeThumbColor: _sage,
                        onChanged: (v) => setState(
                            () => _requiresEvidence = v),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _sage,
                    foregroundColor: _dark,
                    padding:
                        const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: _dark, strokeWidth: 2))
                      : const Text('Asignar actividad',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _labelStyle() {
    return const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Color(0xFF444441));
  }

  InputDecoration _inputDecoration([String? hint]) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(color: Color(0xFFB4B2A9), fontSize: 14),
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
        borderSide:
            const BorderSide(color: Color(0xFF50765D), width: 1.5),
      ),
    );
  }
}
