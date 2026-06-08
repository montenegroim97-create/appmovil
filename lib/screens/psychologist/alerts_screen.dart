import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PsychologistAlertsScreen extends StatelessWidget {
  const PsychologistAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
        title: const Text(
          'Alertas',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1040)),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('alerts')
            .where('psychologistId', isEqualTo: user?.uid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
          debugPrint('Collection: alerts');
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
              child:
                  CircularProgressIndicator(color: Color(0xFFB7D3C0)),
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
                    child: const Text('✅',
                        style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sin alertas',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1040)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No hay alertas pendientes por ahora.',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888780)),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final type = data['type'] as String? ?? 'help_request';
              final read = data['read'] as bool? ?? false;
              final message =
                  data['message'] as String? ?? 'Alerta';
              final ts = data['timestamp'] as Timestamp?;
              final date = ts?.toDate() ?? DateTime.now();

              final styles = {
                'help_request': {
                  'emoji': '🆘',
                  'label': 'Solicitud de ayuda',
                  'bg': Color(0xFFFCEBEB),
                  'border': Color(0xFFF09595),
                },
                'inactivity': {
                  'emoji': '⏳',
                  'label': 'Inactividad',
                  'bg': Color(0xFFFAEEDA),
                  'border': Color(0xFFFAC775),
                },
                'task_overdue': {
                  'emoji': '📋',
                  'label': 'Actividad vencida',
                  'bg': Color(0xFFF0EBFF),
                  'border': Color(0xFFD4BFFF),
                },
                'critical_emotion': {
                  'emoji': '❗',
                  'label': 'Registro crítico',
                  'bg': Color(0xFFFCEBEB),
                  'border': Color(0xFFE2A6A6),
                },
              };

              final style =
                  styles[type] ?? styles['help_request']!;
              final diff = DateTime.now().difference(date);
              String timeAgo;
              if (diff.inMinutes < 60) {
                timeAgo = 'Hace ${diff.inMinutes} min';
              } else if (diff.inHours < 24) {
                timeAgo = 'Hace ${diff.inHours} h';
              } else if (diff.inDays == 1) {
                timeAgo = 'Ayer';
              } else {
                timeAgo = 'Hace ${diff.inDays} días';
              }

              return GestureDetector(
                onTap: () {
                  if (!read) {
                    FirebaseFirestore.instance
                        .collection('alerts')
                        .doc(doc.id)
                        .update({'read': true});
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: read
                        ? const Color(0xFFF5F4F0)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: read
                          ? const Color(0xFFE0DEDB)
                          : style['border'] as Color,
                      width: read ? 0.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: style['bg'] as Color,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(style['emoji'] as String,
                              style:
                                  const TextStyle(fontSize: 18)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 8,
                                      vertical: 3),
                                  decoration: BoxDecoration(
                                    color: read
                                        ? const Color(0xFFE8E6E0)
                                        : style['bg'] as Color,
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    style['label'] as String,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: read
                                            ? const Color(
                                                0xFF888780)
                                            : const Color(
                                                0xFF444441)),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  timeAgo,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF888780)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 13,
                                color: read
                                    ? const Color(0xFF888780)
                                    : const Color(0xFF1A1040),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (!read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE24B4A),
                            shape: BoxShape.circle,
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
    );
  }
}
