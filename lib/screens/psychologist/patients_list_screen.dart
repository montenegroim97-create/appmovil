import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientsListScreen extends StatelessWidget {
  const PatientsListScreen({super.key});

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
          'Mis pacientes',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1040)),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('psychologistId', isEqualTo: user?.uid)
            .where('role', isEqualTo: 'patient')
            .snapshots(),
        builder: (context, snapshot) {
          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
          debugPrint('Collection: users');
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
                    child: const Text('🧑‍💼',
                        style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sin pacientes vinculados',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1040)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Usa el código de vinculación para\nconectarte con tus pacientes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF888780),
                        height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/link-patient'),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: const Text('Vincular paciente'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C5FE6),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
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
              final name = data['displayName'] ??
                  data['email']?.toString().split('@')[0] ??
                  'Paciente';
              final diagnosis = data['diagnosis'] as String? ??
                  'Sin diagnóstico registrado';
              final status = data['treatmentStatus'] as String? ?? 'active';
              final lastEmotion = data['lastEmotionDate'] as String? ?? '';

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
                      Container(
                        width: 48,
                        height: 48,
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
                                fontSize: 20,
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
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1040)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              diagnosis,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF888780),
                                  fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (lastEmotion.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Último registro: $lastEmotion',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFB4B2A9)),
                                ),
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
            },
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Map<String, Map<String, dynamic>> styles = {
      'active': {
        'label': 'Activo',
        'bg': Color(0xFFEAF4EC),
        'text': Color(0xFF2E6B43)
      },
      'inactive': {
        'label': 'Inactivo',
        'bg': Color(0xFFF5F4F0),
        'text': Color(0xFF888780)
      },
      'discharged': {
        'label': 'Alta',
        'bg': Color(0xFFF0F6FF),
        'text': Color(0xFF3A6BA8)
      },
      'on_hold': {
        'label': 'En espera',
        'bg': Color(0xFFFAEEDA),
        'text': Color(0xFF7A4A00)
      },
    };
    final s = styles[status] ?? styles['active']!;

    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
