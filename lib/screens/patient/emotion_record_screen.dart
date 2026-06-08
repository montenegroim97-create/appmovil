// ============================================================
// ARCHIVO: lib/screens/patient/emotion_record_screen.dart
// DESCRIPCIÓN: Registro emocional manual del paciente
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmotionRecordScreen extends StatefulWidget {
  const EmotionRecordScreen({super.key});

  @override
  State<EmotionRecordScreen> createState() => _EmotionRecordScreenState();
}

class _EmotionRecordScreenState extends State<EmotionRecordScreen> {
  // Paso actual: 0=emoción, 1=intensidad, 2=desencadenante, 3=comentario
  int _step = 0;

  String? _selectedEmotion;
  int _intensity = 5;
  String? _selectedTrigger;
  final _commentController = TextEditingController();
  bool _isSaving = false;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  // ✅ Emociones principales — registro manual
  final List<Map<String, String>> _emotions = [
    {'label': 'Alegría',       'emoji': '😄'},
    {'label': 'Calma',         'emoji': '😌'},
    {'label': 'Tranquilidad',  'emoji': '🧘'},
    {'label': 'Tristeza',      'emoji': '😢'},
    {'label': 'Ansiedad',      'emoji': '😰'},
    {'label': 'Estrés',        'emoji': '😫'},
    {'label': 'Enojo',         'emoji': '😡'},
    {'label': 'Miedo',         'emoji': '😨'},
    {'label': 'Confusión',     'emoji': '😕'},
    {'label': 'Soledad',       'emoji': '🥺'},
  ];

  // ✅ Emociones positivas (triggers de logro)
  final List<String> _positiveEmotions = ['Alegría', 'Calma', 'Tranquilidad'];

  // ✅ Triggers según tipo de emoción
  List<String> _getTriggers(String? emotion) {
    if (emotion != null && _positiveEmotions.contains(emotion)) {
      return [
        'Logro personal',
        'Meta alcanzada',
        'Reconocimiento o felicitación',
        'Momento de calidad con alguien',
        'Algo nuevo aprendido o descubierto',
        'Buena noticia recibida',
        'Sin causa aparente',
        'Otro',
      ];
    }
    return [
      'Situación familiar',
      'Problemas en el trabajo / estudio',
      'Conflicto con otra persona',
      'Preocupación económica',
      'Salud propia o de alguien cercano',
      'Recuerdo o pensamiento',
      'Sin causa aparente',
      'Otro',
    ];
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (_selectedEmotion == null) return;
    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isSaving = false);
      return;
    }

    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    try {
      // Obtener psychologistId del paciente (si vinculado)
      String? psychId;
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        psychId = userDoc.data()?['psychologistId'] as String?;
      } catch (_) {}

      final recordData = {
        'patientId': user.uid,
        'psychologistId': psychId ?? '',
        'emotion': _selectedEmotion,
        'intensity': _intensity,
        'trigger': _selectedTrigger ?? 'Sin causa aparente',
        'comment': _commentController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'date': dateKey,
      };

      // ✅ Guarda en colección emotion_records (upsert con merge)
      await FirebaseFirestore.instance
          .collection('emotion_records')
          .doc('${user.uid}_$dateKey')
          .set(recordData, SetOptions(merge: true));

      // Marca el registro diario en users
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'lastEmotionDate': dateKey});

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Error guardando registro: $e');
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // No permite salir sin completar
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Registro emocional · Paso ${_step + 1} de 4',
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _dark),
          ),
          centerTitle: true,
        ),
        body: _isSaving
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFB7D3C0)),
                    SizedBox(height: 16),
                    Text('Guardando tu registro...',
                        style: TextStyle(color: Color(0xFF888780))),
                  ],
                ),
              )
            : Column(
                children: [
                  // Barra de progreso
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / 4,
                      backgroundColor: const Color(0xFFE6E5E0),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(_sage),
                      borderRadius: BorderRadius.circular(10),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _buildStep(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _buildEmotionStep();
      case 1:
        return _buildIntensityStep();
      case 2:
        return _buildTriggerStep();
      case 3:
        return _buildCommentStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ---- PASO 1: Selección de emoción ----
  Widget _buildEmotionStep() {
    return SingleChildScrollView(
      key: const ValueKey(0),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Cómo te sientes\nahora mismo?',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _dark,
                  height: 1.2)),
          const SizedBox(height: 6),
          const Text('Selecciona la emoción que mejor te describe.',
              style: TextStyle(fontSize: 14, color: Color(0xFF888780))),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: _emotions.map((e) {
              final isSelected = _selectedEmotion == e['label'];
              return GestureDetector(
                onTap: () => setState(() => _selectedEmotion = e['label']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _sage
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF50765D)
                          : const Color(0xFFE6E5E0),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(e['emoji']!,
                          style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(e['label']!,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? _dark
                                  : const Color(0xFF444441))),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          _NextButton(
            label: 'Continuar',
            enabled: _selectedEmotion != null,
            onTap: () => setState(() => _step = 1),
          ),
        ],
      ),
    );
  }

  // ---- PASO 2: Intensidad ----
  Widget _buildIntensityStep() {
    return SingleChildScrollView(
      key: const ValueKey(1),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Qué tan intensa\nes esa emoción?',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _dark,
                  height: 1.2)),
          const SizedBox(height: 6),
          const Text('Desliza para indicar la intensidad del 1 al 10.',
              style: TextStyle(fontSize: 14, color: Color(0xFF888780))),
          const SizedBox(height: 40),

          // Indicador visual
          Center(
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _sage.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(color: _sage, width: 3),
              ),
              child: Center(
                child: Text(
                  '$_intensity',
                  style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: _dark),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Leve', style: TextStyle(color: Color(0xFF888780))),
              Text('Muy intensa',
                  style: TextStyle(color: Color(0xFF888780))),
            ],
          ),

          Slider(
            value: _intensity.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: _sage,
            inactiveColor: const Color(0xFFE6E5E0),
            label: '$_intensity',
            onChanged: (v) => setState(() => _intensity = v.round()),
          ),

          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step = 0),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFE6E5E0)),
                  ),
                  child: const Text('Atrás',
                      style: TextStyle(color: _dark)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _NextButton(
                  label: 'Continuar',
                  enabled: true,
                  onTap: () => setState(() => _step = 2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- PASO 3: Desencadenante ----
  Widget _buildTriggerStep() {
    return SingleChildScrollView(
      key: const ValueKey(2),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Qué crees que\ndesencadenó esta emoción?',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _dark,
                  height: 1.2)),
          const SizedBox(height: 6),
          const Text('Selecciona la opción más cercana.',
              style: TextStyle(fontSize: 14, color: Color(0xFF888780))),
          const SizedBox(height: 24),

          ..._getTriggers(_selectedEmotion).map((t) {
            final isSelected = _selectedTrigger == t;
            return GestureDetector(
              onTap: () => setState(() => _selectedTrigger = t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? _sage : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF50765D)
                        : const Color(0xFFE6E5E0),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(t,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: _dark)),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF50765D), size: 20),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step = 1),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFE6E5E0)),
                  ),
                  child: const Text('Atrás',
                      style: TextStyle(color: _dark)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _NextButton(
                  label: 'Continuar',
                  enabled: _selectedTrigger != null,
                  onTap: () => setState(() => _step = 3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- PASO 4: Comentario opcional ----
  Widget _buildCommentStep() {
    return SingleChildScrollView(
      key: const ValueKey(3),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('¿Quieres agregar\nalgo más?',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _dark,
                  height: 1.2)),
          const SizedBox(height: 6),
          const Text(
              'Este comentario es opcional. Tu psicólogo podrá verlo.',
              style: TextStyle(fontSize: 14, color: Color(0xFF888780))),
          const SizedBox(height: 24),

          // Resumen del registro
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _SummaryRow(
                    label: 'Emoción', value: _selectedEmotion ?? ''),
                _SummaryRow(
                    label: 'Intensidad', value: '$_intensity / 10'),
                _SummaryRow(
                    label: 'Desencadenante',
                    value: _selectedTrigger ?? ''),
              ],
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: _commentController,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Escribe aquí si lo deseas... (opcional)',
              hintStyle: const TextStyle(
                  color: Color(0xFFB4B2A9), fontSize: 14),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: _sage, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step = 2),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFE6E5E0)),
                  ),
                  child: const Text('Atrás',
                      style: TextStyle(color: _dark)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _NextButton(
                  label: 'Guardar registro',
                  enabled: true,
                  onTap: _saveRecord,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---- Widgets auxiliares ----

class _NextButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _NextButton(
      {required this.label, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB7D3C0),
          foregroundColor: const Color(0xFF1A1040),
          disabledBackgroundColor: const Color(0xFFE6E5E0),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: Text(label,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888780),
                  fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1A1040),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}