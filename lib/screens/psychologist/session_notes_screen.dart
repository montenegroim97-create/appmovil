import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SessionNotesScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const SessionNotesScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<SessionNotesScreen> createState() => _SessionNotesScreenState();
}

class _SessionNotesScreenState extends State<SessionNotesScreen> {
  bool _showForm = false;

  final _observationsController = TextEditingController();
  final _evolutionController = TextEditingController();
  final _agreementsController = TextEditingController();
  final _goalsController = TextEditingController();
  final _commentsController = TextEditingController();

  bool _isSaving = false;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  @override
  void dispose() {
    _observationsController.dispose();
    _evolutionController.dispose();
    _agreementsController.dispose();
    _goalsController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_observationsController.text.trim().isEmpty &&
        _evolutionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Agrega al menos observaciones o evolución'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    await FirebaseFirestore.instance
        .collection('session_notes')
        .add({
      'patientId': widget.patientId,
      'observations': _observationsController.text.trim(),
      'evolution': _evolutionController.text.trim(),
      'agreements': _agreementsController.text.trim(),
      'goals': _goalsController.text.trim(),
      'clinicalComments': _commentsController.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    _observationsController.clear();
    _evolutionController.clear();
    _agreementsController.clear();
    _goalsController.clear();
    _commentsController.clear();

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _showForm = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Nota clínica guardada'),
        backgroundColor: _sage,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.patientName,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _dark)),
            const Text('Notas clínicas',
                style: TextStyle(
                    fontSize: 12, color: Color(0xFF888780))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(
                _showForm
                    ? Icons.close_rounded
                    : Icons.add_rounded,
                color: _dark,
                size: 28,
              ),
              onPressed: () =>
                  setState(() => _showForm = !_showForm),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.fastOutSlowIn,
            height: _showForm ? null : 0,
            child: _showForm
                ? Container(
                    margin: const EdgeInsets.fromLTRB(
                        20, 0, 20, 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EBFF),
                      borderRadius:
                          BorderRadius.circular(24),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nueva nota clínica',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _dark),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Estas notas son privadas y solo visibles para ti.',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6E6D66)),
                          ),
                          const SizedBox(height: 16),
                          _noteField(
                              'Observaciones',
                              _observationsController,
                              3),
                          const SizedBox(height: 12),
                          _noteField(
                              'Evolución',
                              _evolutionController,
                              3),
                          const SizedBox(height: 12),
                          _noteField('Acuerdos',
                              _agreementsController, 2),
                          const SizedBox(height: 12),
                          _noteField(
                              'Objetivos',
                              _goalsController,
                              2),
                          const SizedBox(height: 12),
                          _noteField(
                              'Comentarios clínicos',
                              _commentsController,
                              2),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isSaving
                                  ? null
                                  : _saveNote,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _dark,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            14)),
                                elevation: 0,
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child:
                                          CircularProgressIndicator(
                                              color:
                                                  Colors.white,
                                              strokeWidth: 2))
                                  : const Text(
                                      'Guardar nota',
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight:
                                              FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('session_notes')
                  .where('patientId',
                      isEqualTo: widget.patientId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: _sage),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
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
                                offset:
                                    const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Text('📝',
                              style: TextStyle(
                                  fontSize: 48)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Sin notas clínicas',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _dark),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Las notas que registres aparecerán aquí.',
                          style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF888780)),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      20, 8, 20, 30),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc =
                        snapshot.data!.docs[index];
                    final data =
                        doc.data() as Map<String, dynamic>;
                    final ts =
                        data['createdAt'] as Timestamp?;
                    final date =
                        ts?.toDate() ?? DateTime.now();

                    return Container(
                      margin: const EdgeInsets.only(
                          bottom: 12),
                      padding:
                          const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset:
                                const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${date.day}/${date.month}/${date.year} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                                fontSize: 12,
                                color:
                                    Color(0xFF888780),
                                fontWeight:
                                    FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          if ((data['observations']
                                      as String? ??
                                  '')
                              .isNotEmpty) ...[
                            const Text('Observaciones',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                        FontWeight.w600,
                                    color: _dark)),
                            Text(
                              data['observations'] ??
                                  '',
                              style: const TextStyle(
                                  fontSize: 14,
                                  color:
                                      Color(0xFF5A5954),
                                  height: 1.5),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if ((data['evolution']
                                      as String? ??
                                  '')
                              .isNotEmpty) ...[
                            const Text('Evolución',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                        FontWeight.w600,
                                    color: _dark)),
                            Text(
                              data['evolution'] ?? '',
                              style: const TextStyle(
                                  fontSize: 14,
                                  color:
                                      Color(0xFF5A5954),
                                  height: 1.5),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if ((data['agreements']
                                      as String? ??
                                  '')
                              .isNotEmpty)
                            _noteLine(
                                'Acuerdos',
                                data['agreements']),
                          if ((data['goals'] as String? ??
                                  '')
                              .isNotEmpty)
                            _noteLine(
                                'Objetivos',
                                data['goals']),
                          if ((data['clinicalComments']
                                      as String? ??
                                  '')
                              .isNotEmpty)
                            _noteLine(
                                'Comentarios',
                                data[
                                    'clinicalComments']),
                        ],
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

  Widget _noteLine(String label, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF888780))),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5A5954))),
          ),
        ],
      ),
    );
  }

  Widget _noteField(
      String label,
      TextEditingController controller,
      int lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _dark)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: lines,
          textCapitalization:
              TextCapitalization.sentences,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}
