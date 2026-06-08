import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentsPatientScreen extends StatelessWidget {
  const AppointmentsPatientScreen({super.key});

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
        title: const Text('Mis citas',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1040))),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('patientId', isEqualTo: user?.uid)
            .orderBy('dateTime', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
          debugPrint('Collection: appointments');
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
                    child: const Text('📅',
                        style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 24),
                  const Text('Sin citas agendadas',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1040))),
                  const SizedBox(height: 8),
                  const Text(
                    'Tu psicólogo agendará las citas\ny aparecerán aquí.',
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
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final ts = data['dateTime'] as Timestamp?;
              final dt = ts?.toDate() ?? DateTime.now();
              final status = data['status'] as String? ?? 'scheduled';
              final modality = data['modality'] as String? ?? 'presencial';
              final observations = data['observations'] as String? ?? '';

              final isPast = dt.isBefore(DateTime.now());
              final isToday = dt.day == DateTime.now().day &&
                  dt.month == DateTime.now().month &&
                  dt.year == DateTime.now().year;

              String statusLabel;
              Color statusColor;
              switch (status) {
                case 'completed':
                  statusLabel = 'Completada';
                  statusColor = const Color(0xFF2E6B43);
                  break;
                case 'cancelled':
                  statusLabel = 'Cancelada';
                  statusColor = const Color(0xFFA32D2D);
                  break;
                default:
                  statusLabel = isPast ? 'Vencida' : 'Programada';
                  statusColor = isPast
                      ? const Color(0xFF888780)
                      : const Color(0xFF378ADD);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isToday
                            ? const Color(0xFFEAF4EC)
                            : const Color(0xFFF5F4F0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${dt.day}/${dt.month}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isToday
                                  ? const Color(0xFF2E6B43)
                                  : const Color(0xFF888780),
                            ),
                          ),
                          Text(
                            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1040)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                modality == 'online'
                                    ? Icons.videocam_outlined
                                    : Icons.location_on_outlined,
                                size: 13,
                                color: const Color(0xFF888780),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                modality == 'online'
                                    ? 'Videollamada'
                                    : 'Presencial',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF888780),
                                    fontWeight: FontWeight.w500),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: statusColor),
                                ),
                              ),
                            ],
                          ),
                          if (observations.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              observations,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF888780),
                                  height: 1.4),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
