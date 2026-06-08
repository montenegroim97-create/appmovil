import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  static const Map<String, Map<String, dynamic>> _typeMeta = {
    'video': {
      'emoji': '🎬',
      'label': 'Video',
      'color': Color(0xFFFCEBEB),
    },
    'audio': {
      'emoji': '🎧',
      'label': 'Audio',
      'color': Color(0xFFE6F1FB),
    },
    'reading': {
      'emoji': '📖',
      'label': 'Lectura',
      'color': Color(0xFFFAEEDA),
    },
    'website': {
      'emoji': '🌐',
      'label': 'Sitio web',
      'color': Color(0xFFF0EBFF),
    },
    'document': {
      'emoji': '📄',
      'label': 'Documento',
      'color': Color(0xFFF5F4F0),
    },
    'other': {
      'emoji': '🔗',
      'label': 'Recurso',
      'color': Color(0xFFF5F4F0),
    },
  };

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
          'Recursos terapéuticos',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
              color: Color(0xFF1A1040)),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('resources')
            .where('patientId', isEqualTo: user?.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
          debugPrint('Collection: resources');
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
                    child: const Text('📚', style: TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Sin recursos asignados',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1040)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tu psicólogo compartirá recursos\ncontigo cuando lo considere adecuado.',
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
              final type = data['type'] as String? ?? 'other';
              final meta = _typeMeta[type] ?? _typeMeta['other']!;
              final title = data['title'] as String? ?? 'Recurso';
              final description = data['description'] as String? ?? '';
              final url = data['url'] as String? ?? '';

              return GestureDetector(
                onTap: () async {
                  if (url.isNotEmpty) {
                    final uri = Uri.tryParse(url);
                    if (uri != null && await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFFE8E6E0), width: 0.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: meta['color'] as Color,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(meta['emoji'] as String,
                              style: const TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (meta['color'] as Color)
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                meta['label'] as String,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF444441)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              title,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1040)),
                            ),
                            if (description.isNotEmpty) ...[
                              const SizedBox(height: 4),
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
                          ],
                        ),
                      ),
                      const Icon(Icons.open_in_new_rounded,
                          size: 18, color: Color(0xFFB4B2A9)),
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
