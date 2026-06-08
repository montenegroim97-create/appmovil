// ============================================================
// ARCHIVO: lib/screens/patient/diary_screen.dart
// DESCRIPCIÓN: Diario terapéutico del paciente
// MIGRACIÓN: diary_screen.dart (student) → diary_screen.dart (patient)
//
// CAMBIOS RESPECTO AL ORIGINAL:
//   · Colección Firestore: 'diary' → 'journal_entries'
//   · Campo 'userId'      → 'patientId'
//   · Campo 'timestamp'   → FieldValue.serverTimestamp() (consistencia)
//   · Selector de ánimo eliminado: el registro emocional es exclusivo
//     de emotion_record_screen. El diario es solo texto reflexivo.
//   · Bordes de tarjeta: color único neutro en lugar de colores por mood
//     (el mood ya no forma parte de esta pantalla)
//   · Textos adaptados al contexto terapéutico ("diario terapéutico",
//     "reflexiones", "notas de sesión", etc.)
//   · Nuevo campo opcional 'sessionTag': el paciente puede etiquetar
//     si la entrada está relacionada con una sesión reciente.
//   · Diseño visual (paleta, layout, animaciones) sin cambios.
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  bool _showForm = false;
  final _textController = TextEditingController();
  String? _selectedTag; // Etiqueta opcional de sesión
  bool _isSaving = false;

  // ── Paleta heredada ──────────────────────────────────────
  static const Color _sageGreen = Color(0xFFB7D3C0);
  static const Color _darkText = Color(0xFF1A1040);
  static const Color _lightBg = Color(0xFFFAFAFA);

  // Etiquetas contextuales disponibles para el paciente
  final List<Map<String, String>> _tags = [
    {'label': 'Reflexión libre', 'emoji': '📝'},
    {'label': 'Después de sesión', 'emoji': '🛋️'},
    {'label': 'Pensamiento difícil', 'emoji': '🌧️'},
    {'label': 'Logro personal', 'emoji': '⭐'},
    {'label': 'Gratitud', 'emoji': '🌱'},
  ];

  // Color del borde izquierdo de cada etiqueta
  final List<Color> _tagBorders = [
    const Color(0xFFD3D1C7), // Gris neutro
    const Color(0xFFB7D3C0), // Salvia
    const Color(0xFFFFD494), // Naranja suave
    const Color(0xFFA5E0CB), // Verde esmeralda suave
    const Color(0xFFC5E0A5), // Verde hoja suave
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  int get _tagIndex =>
      _selectedTag == null
          ? 0
          : _tags.indexWhere((t) => t['label'] == _selectedTag).clamp(0, 4);

  Future<void> _saveEntry() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Escribe algo antes de guardar'),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isSaving = false);
      return;
    }

    // ── Obtener psychologistId (si vinculado) ───────────────
    String? psychId;
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      psychId = userDoc.data()?['psychologistId'] as String?;
    } catch (_) {}

    // ── Colección: journal_entries ──────────────────────────
    try {
      await FirebaseFirestore.instance.collection('journal_entries').add({
        'patientId': user.uid,
        'psychologistId': psychId ?? '',
        'text': _textController.text.trim(),
        'sessionTag': _selectedTag ?? 'Reflexión libre',
        'tagIndex': _tagIndex,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _textController.clear();
      setState(() {
        _isSaving = false;
        _showForm = false;
        _selectedTag = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Entrada guardada'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _deleteEntry(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar entrada',
            style: TextStyle(
                color: _darkText, fontWeight: FontWeight.bold)),
        content: const Text(
            'Esta entrada se borrará permanentemente. ¿Estás seguro?',
            style: TextStyle(color: Color(0xFF5A5954))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar',
                style: TextStyle(color: Color(0xFF888780))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFF0F0),
              foregroundColor: const Color(0xFFE24B4A),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('journal_entries')
            .doc(docId)
            .delete();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: $e'),
            backgroundColor: const Color(0xFFE24B4A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1) return 'Ayer';
    return '${date.day}/${date.month}/${date.year}';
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
          'Diario terapéutico',   // era 'Mi diario'
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
              color: _darkText),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(
                _showForm ? Icons.close_rounded : Icons.add_rounded,
                color: _darkText,
                size: 28,
              ),
              onPressed: () => setState(() => _showForm = !_showForm),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── FORMULARIO NUEVA ENTRADA ───────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.fastOutSlowIn,
            height: _showForm ? null : 0,
            child: _showForm
                ? Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4EC),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Encabezado del form ──────────────
                        const Text(
                          '¿Qué quieres registrar hoy?',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _darkText),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Este espacio es privado. Escribe con libertad.',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6E6D66),
                              fontWeight: FontWeight.w500),
                        ),

                        const SizedBox(height: 16),

                        // ── Selector de etiqueta ─────────────
                        SizedBox(
                          height: 36,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _tags.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final tag = _tags[i];
                              final isSelected =
                                  _selectedTag == tag['label'] ||
                                  (_selectedTag == null && i == 0);
                              return GestureDetector(
                                onTap: () => setState(() =>
                                    _selectedTag = tag['label']),
                                child: AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _darkText
                                        : Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${tag['emoji']} ${tag['label']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF6E6D66),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Campo de texto ───────────────────
                        TextField(
                          controller: _textController,
                          maxLines: 5,
                          textCapitalization:
                              TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText:
                                'Escribe tus pensamientos, reflexiones o lo que viviste hoy...',
                            hintStyle: const TextStyle(
                                color: Color(0xFFB4B2A9), fontSize: 14),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                  color: _sageGreen, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveEntry,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _darkText,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2))
                                : const Text('Guardar en mi diario',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── LISTA DE ENTRADAS ──────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('journal_entries')       // colección migrada
                  .where('patientId', isEqualTo: user?.uid) // campo migrado
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                debugPrint('===== FIRESTORE DIAGNOSTIC =====');
                debugPrint('Collection: journal_entries');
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
                          const Text(
                            'Error de Firestore',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkText),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF888780)),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: _sageGreen),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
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
                                color: Colors.black
                                    .withValues(alpha: 0.03),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                          child: const Text('📓',
                              style: TextStyle(fontSize: 48)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Tu diario está vacío',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.3,
                              color: _darkText),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Toca el "+" para escribir\ntu primera reflexión.',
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

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final ts = data['timestamp'] as Timestamp?;
                    final date = ts?.toDate() ?? DateTime.now();

                    // Color del borde según etiqueta (tagIndex)
                    final tagIndex =
                        (data['tagIndex'] as int? ?? 0).clamp(0, 4);
                    final borderColor = _tagBorders[tagIndex];
                    final tag = data['sessionTag'] as String? ??
                        'Reflexión libre';

                    return Dismissible(
                      key: Key(doc.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFE24B4A),
                            size: 28),
                      ),
                      confirmDismiss: (_) async {
                        await _deleteEntry(doc.id);
                        return false;
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border(
                            left: BorderSide(
                                color: borderColor, width: 4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Encabezado de la tarjeta ───────
                            Row(
                              children: [
                                // Etiqueta de tipo de entrada
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F4F0),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    tag,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF6E6D66)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Fecha
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F4F0),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _formatDate(date),
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF6E6D66)),
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => _deleteEntry(doc.id),
                                  child: const Icon(
                                      Icons.more_horiz_rounded,
                                      size: 20,
                                      color: Color(0xFFB4B2A9)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // ── Texto de la entrada ────────────
                            Text(
                              data['text'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                color: _darkText,
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}