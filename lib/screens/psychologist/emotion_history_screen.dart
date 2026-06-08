// ============================================================
// ARCHIVO: lib/screens/psychologist/emotion_history_screen.dart
// DESCRIPCIÓN: Seguimiento emocional del paciente — solo psicólogo
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmotionHistoryScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const EmotionHistoryScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<EmotionHistoryScreen> createState() => _EmotionHistoryScreenState();
}

class _EmotionHistoryScreenState extends State<EmotionHistoryScreen> {
  final List<Map<String, dynamic>> _records = [];
  bool _loading = true;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);
  static const Color _bg = Color(0xFFFAFAFA);

  // Colores por emoción
  static const Map<String, Color> _emotionColors = {
    'Alegría':      Color(0xFF4FBE97),
    'Calma':        Color(0xFF8EBE59),
    'Tranquilidad': Color(0xFF8EBE59),
    'Tristeza':     Color(0xFF378ADD),
    'Ansiedad':     Color(0xFFFFB347),
    'Estrés':       Color(0xFFFF7E7E),
    'Enojo':        Color(0xFFE24B4A),
    'Miedo':        Color(0xFFB4B2A9),
    'Confusión':    Color(0xFFB4B2A9),
    'Soledad':      Color(0xFF7C5FE6),
  };

  static const Map<String, String> _emotionEmojis = {
    'Alegría':      '😄',
    'Calma':        '😌',
    'Tranquilidad': '🧘',
    'Tristeza':     '😢',
    'Ansiedad':     '😰',
    'Estrés':       '😫',
    'Enojo':        '😡',
    'Miedo':        '😨',
    'Confusión':    '😕',
    'Soledad':      '🥺',
  };

  @override
  void initState() {
    super.initState();
    _loadEmotionHistory();
  }

  Future<void> _loadEmotionHistory() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('emotion_records')
        .where('patientId', isEqualTo: widget.patientId)
        .where('psychologistId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .limit(30)
        .get();

    if (!mounted) return;
    setState(() {
      _records.clear();
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final timestamp = data['timestamp'] as Timestamp?;
        _records.add({
          'emotion':   data['emotion'] as String? ?? 'Sin registro',
          'intensity': data['intensity'] as int? ?? 0,
          'trigger':   data['trigger'] as String? ?? '',
          'comment':   data['comment'] as String? ?? '',
          'date':      timestamp?.toDate() ?? DateTime.now(),
        });
      }
      _loading = false;
    });
  }

  // ---- Estadísticas calculadas ----

  double get _avgIntensity {
    if (_records.isEmpty) return 0;
    final sum = _records.fold<int>(0, (a, b) => a + (b['intensity'] as int));
    return sum / _records.length;
  }

  String get _dominantEmotion {
    if (_records.isEmpty) return '—';
    final counts = <String, int>{};
    for (final r in _records) {
      final e = r['emotion'] as String;
      counts[e] = (counts[e] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  int get _registrationCount => _records.length;

  // Frecuencia semanal (últimos 7 días con registro)
  int get _weeklyCount {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _records.where((r) =>
        (r['date'] as DateTime).isAfter(cutoff)).length;
  }

  String _formatDay(DateTime date) {
    final diff = DateTime.now().difference(date).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    return '${date.day}/${date.month}';
  }

  Color _colorFor(String emotion) =>
      _emotionColors[emotion] ?? const Color(0xFFB4B2A9);

  String _emojiFor(String emotion) =>
      _emotionEmojis[emotion] ?? '😐';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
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
            const Text('Seguimiento emocional',
                style: TextStyle(
                    fontSize: 12, color: Color(0xFF888780))),
          ],
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _sage))
          : _records.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _loadEmotionHistory,
                  color: _sage,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---- ESTADÍSTICAS ----
                        Row(
                          children: [
                            _StatCard(
                              label: 'Registros totales',
                              value: '$_registrationCount',
                              emoji: '📋',
                              color: const Color(0xFFF0F6FF),
                              shadow: const Color(0xFFD6E6FF),
                            ),
                            const SizedBox(width: 16),
                            _StatCard(
                              label: 'Esta semana',
                              value: '$_weeklyCount días',
                              emoji: '📅',
                              color: const Color(0xFFEAF4EC),
                              shadow: const Color(0xFFCDE2D4),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // ---- RESUMEN GENERAL ----
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: _sage,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: _sage.withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  _emojiFor(_dominantEmotion),
                                  style:
                                      const TextStyle(fontSize: 36),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text('Emoción predominante',
                                        style: TextStyle(
                                            color: Color(0x991A1040),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                    const SizedBox(height: 2),
                                    Text(_dominantEmotion,
                                        style: const TextStyle(
                                            color: _dark,
                                            fontSize: 22,
                                            letterSpacing: -0.5,
                                            fontWeight:
                                                FontWeight.w800)),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Intensidad promedio: ${_avgIntensity.toStringAsFixed(1)}/10',
                                      style: const TextStyle(
                                          color: Color(0xBB1A1040),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ---- GRÁFICA ÚLTIMOS 7 DÍAS ----
                        const Text('Intensidad últimos 7 días',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.3,
                                color: _dark)),
                        const SizedBox(height: 16),
                        _IntensityChart(
                          records: _records.take(7).toList().reversed.toList(),
                          colorFor: _colorFor,
                          emojiFor: _emojiFor,
                          formatDay: _formatDay,
                        ),

                        const SizedBox(height: 32),

                        // ---- HISTORIAL COMPLETO ----
                        const Text('Historial de registros',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.3,
                                color: _dark)),
                        const SizedBox(height: 16),

                        ..._records.map((r) {
                          final emotion = r['emotion'] as String;
                          final intensity = r['intensity'] as int;
                          final trigger = r['trigger'] as String;
                          final comment = r['comment'] as String;
                          final date = r['date'] as DateTime;
                          final color = _colorFor(emotion);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(_emojiFor(emotion),
                                        style: const TextStyle(
                                            fontSize: 24)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(emotion,
                                              style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  color: _dark)),
                                          Text(_formatDay(date),
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(
                                                      0xFF888780))),
                                        ],
                                      ),
                                    ),
                                    // Intensidad visual
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4),
                                      decoration: BoxDecoration(
                                        color: color
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '$intensity/10',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: color),
                                      ),
                                    ),
                                  ],
                                ),
                                if (trigger.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  const Divider(height: 1,
                                      color: Color(0xFFF0EEE8)),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('⚡ ',
                                          style: TextStyle(
                                              fontSize: 13)),
                                      Expanded(
                                        child: Text(trigger,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                color:
                                                    Color(0xFF6E6D66),
                                                fontWeight:
                                                    FontWeight.w500)),
                                      ),
                                    ],
                                  ),
                                ],
                                if (comment.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('💬 ',
                                          style: TextStyle(
                                              fontSize: 13)),
                                      Expanded(
                                        child: Text(
                                          '"$comment"',
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF888780),
                                              fontStyle:
                                                  FontStyle.italic),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Text('📊',
                  style: TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 24),
            const Text('Sin registros aún',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _dark)),
            const SizedBox(height: 8),
            Text(
              '${widget.patientName} aún no ha registrado\nninguna emoción.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF888780),
                  height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- WIDGET: Tarjeta estadística ----
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  final Color color;
  final Color shadow;

  const _StatCard({
    required this.label,
    required this.value,
    required this.emoji,
    required this.color,
    required this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: shadow.withValues(alpha: 0.5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 12),
            Text(value,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Color(0xFF1A1040))),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6E6D66))),
          ],
        ),
      ),
    );
  }
}

// ---- WIDGET: Gráfica de intensidad ----
class _IntensityChart extends StatelessWidget {
  final List<Map<String, dynamic>> records;
  final Color Function(String) colorFor;
  final String Function(String) emojiFor;
  final String Function(DateTime) formatDay;

  const _IntensityChart({
    required this.records,
    required this.colorFor,
    required this.emojiFor,
    required this.formatDay,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Container(
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Text('Sin datos esta semana',
            style: TextStyle(
                color: Color(0xFF888780), fontSize: 14)),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: records.map((r) {
          final emotion = r['emotion'] as String;
          final intensity = r['intensity'] as int;
          final date = r['date'] as DateTime;
          final barHeight = 20.0 + (intensity * 10.0);
          final color = colorFor(emotion);

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(emojiFor(emotion),
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutQuart,
                width: 32,
                height: barHeight,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$intensity',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color),
              ),
              Text(
                formatDay(date),
                style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF888780),
                    fontWeight: FontWeight.w500),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}