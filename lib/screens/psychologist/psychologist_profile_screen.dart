import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PsychologistProfileScreen extends StatefulWidget {
  const PsychologistProfileScreen({super.key});

  @override
  State<PsychologistProfileScreen> createState() =>
      _PsychologistProfileScreenState();
}

class _PsychologistProfileScreenState
    extends State<PsychologistProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _loading = true;
  int _patientCount = 0;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final count = await FirebaseFirestore.instance
        .collection('users')
        .where('psychologistId', isEqualTo: user.uid)
        .where('role', isEqualTo: 'patient')
        .count()
        .get();

    if (!mounted) return;
    setState(() {
      _userData = doc.data();
      _patientCount = count.count ?? 0;
      _loading = false;
    });
  }

  Future<void> _editDisplayName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final currentName = _userData?['displayName'] as String? ?? '';
    final controller = TextEditingController(text: currentName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Editar nombre',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: _dark)),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Tu nombre',
            filled: true,
            fillColor: const Color(0xFFF5F4F0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar',
                style: TextStyle(color: Color(0xFF888780))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: _sage,
              foregroundColor: _dark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName != null && newName.isNotEmpty && newName != currentName) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'displayName': newName});
      if (!mounted) return;
      _userData?['displayName'] = newName;
      setState(() {});
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/splash');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = _userData?['displayName'] ??
        user?.email?.split('@')[0] ??
        'Psicólogo';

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
        title: const Text(
          'Mi perfil',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _dark),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded,
                color: Color(0xFF888780), size: 22),
            onPressed: _signOut,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: _sage))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4EC),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: _sage, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: _sage
                                    .withValues(alpha: 0.3),
                                blurRadius: 15,
                                offset:
                                    const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('🧑‍⚕️',
                                style: TextStyle(
                                    fontSize: 40)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _editDisplayName,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: _dark),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.edit_rounded,
                                  size: 16, color: Color(0xFF888780)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF888780)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      _StatCard(
                        value: '$_patientCount',
                        label: 'Pacientes',
                        emoji: '🧑‍💼',
                      ),
                      const SizedBox(width: 16),
                      _StatCard(
                        value: '🧑‍⚕️',
                        label: 'Psicólogo',
                        emoji: '✅',
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  const Text('Vinculación',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _dark)),
                  const SizedBox(height: 8),
                  const Text(
                    'Para vincular a un paciente, necesitas su código de 6 dígitos.',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E6D66),
                        height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(
                          context, '/link-patient'),
                      icon: const Icon(
                          Icons.link_rounded, size: 20),
                      label: const Text(
                          'Vincular paciente'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _sage,
                        foregroundColor: _dark,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Text('Información',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _dark)),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: 0.03),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _infoRow(Icons.person_outline,
                            'Nombre', name),
                        const Divider(
                            height: 20,
                            color: Color(0xFFF0EEE8)),
                        _infoRow(Icons.email_outlined,
                            'Correo', user?.email ?? ''),
                        const Divider(
                            height: 20,
                            color: Color(0xFFF0EEE8)),
                        _infoRow(Icons.badge_outlined,
                            'Rol', 'Psicólogo'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _infoRow(
      IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon,
            size: 20, color: const Color(0xFF888780)),
        const SizedBox(width: 12),
        Text(label,
            style: const TextStyle(
                fontSize: 13, color: Color(0xFF888780))),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _dark)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const _StatCard({
    required this.value,
    required this.label,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF4EC),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji,
                style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1040))),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6E6D66))),
          ],
        ),
      ),
    );
  }
}
