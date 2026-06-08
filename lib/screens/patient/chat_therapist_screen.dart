// ============================================================
// ARCHIVO: lib/screens/patient/chat_therapist_screen.dart
// DESCRIPCIÓN: Chat directo Paciente ↔ Psicólogo (sin IA)
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatTherapistScreen extends StatefulWidget {
  const ChatTherapistScreen({super.key});

  @override
  State<ChatTherapistScreen> createState() =>
      _ChatTherapistScreenState();
}

class _ChatTherapistScreenState extends State<ChatTherapistScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _chatId;
  String? _psychologistId;
  String? _psychologistName;
  bool _isLoading = true;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);
  static const Color _bg = Color(0xFFFAFAFA);

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initChat() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final linkedPsychologistId =
          userDoc.data()?['psychologistId'] as String?;

      if (linkedPsychologistId == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final psychDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(linkedPsychologistId)
          .get();

      final psychName = psychDoc.data()?['displayName'] as String? ??
          psychDoc.data()?['email']?.split('@')[0] ?? 'Psicólogo';

      final ids = [user.uid, linkedPsychologistId]..sort();
      final chatId = ids.join('_');

      final chatRef =
          FirebaseFirestore.instance.collection('messages').doc(chatId);
      final chatDoc = await chatRef.get();
      if (!chatDoc.exists) {
        await chatRef.set({
          'participants': [user.uid, linkedPsychologistId],
          'createdAt': FieldValue.serverTimestamp(),
          'lastMessage': '',
          'lastMessageAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      setState(() {
        _chatId = chatId;
        _psychologistId = linkedPsychologistId;
        _psychologistName = psychName;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error inicializando chat: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _chatId == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
    _inputController.clear();

    final messageData = {
      'senderId': user.uid,
      'content': text,
      'type': 'text',
      'timestamp': FieldValue.serverTimestamp(),
      'read': false,
    };

    // Guardar mensaje en subcolección
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(_chatId)
        .collection('chat')
        .add(messageData);

    // Actualizar último mensaje
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(_chatId)
        .update({
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
    });

    _scrollToBottom();
    } catch (e) {
      debugPrint('Error enviando mensaje: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                  child: Text('🧑‍⚕️',
                      style: TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _psychologistName ?? 'Tu psicólogo',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _dark),
                ),
                const Text('En línea',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF4FBE97),
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _sage))
          : _chatId == null
              ? _buildNoPsychologist()
              : Column(
                  children: [
                    // ---- MENSAJES EN TIEMPO REAL ----
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('messages')
                            .doc(_chatId)
                            .collection('chat')
                            .orderBy('timestamp', descending: false)
                            .snapshots(),
                        builder: (context, snapshot) {
                          debugPrint('===== FIRESTORE DIAGNOSTIC =====');
                          debugPrint('Collection: messages/chat');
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
                                    const Text('Error de Firestore', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _dark)),
                                    const SizedBox(height: 8),
                                    Text('${snapshot.error}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF888780))),
                                  ],
                                ),
                              ),
                            );
                          }

                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator(
                                    color: _sage));
                          }

                          final docs = snapshot.data?.docs ?? [];

                          if (docs.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Text('💬',
                                      style:
                                          TextStyle(fontSize: 48)),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Inicia la conversación con\n$_psychologistName',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF888780)),
                                  ),
                                ],
                              ),
                            );
                          }

                          WidgetsBinding.instance
                              .addPostFrameCallback(
                                  (_) => _scrollToBottom());

                          return ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data = docs[index].data()
                                  as Map<String, dynamic>;
                              final isMe =
                                  data['senderId'] == user?.uid;
                              return _MessageBubble(
                                content: data['content'] ?? '',
                                isMe: isMe,
                              );
                            },
                          );
                        },
                      ),
                    ),

                    // ---- INPUT ----
                    Container(
                      padding: const EdgeInsets.fromLTRB(
                          20, 12, 20, 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: 0.03),
                            blurRadius: 20,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              maxLines: null,
                              textCapitalization:
                                  TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: 'Escribe un mensaje...',
                                hintStyle: const TextStyle(
                                    color: Color(0xFFB4B2A9),
                                    fontSize: 14),
                                filled: true,
                                fillColor: _bg,
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _sendMessage,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _sage,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: _sage.withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.send_rounded,
                                  color: _dark, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildNoPsychologist() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧑‍⚕️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text('Sin psicólogo vinculado',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _dark)),
            const SizedBox(height: 8),
            const Text(
              'Aún no tienes un psicólogo asignado.\nContacta a tu institución para vincularte.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 14, color: Color(0xFF888780)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: _sage,
                foregroundColor: _dark,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('Volver al inicio'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String content;
  final bool isMe;

  const _MessageBubble(
      {required this.content, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment:
          isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.symmetric(
            horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFB7D3C0) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isMe ? 20 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: isMe
                  ? const Color(0xFFB7D3C0).withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          content,
          style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF1A1040),
              height: 1.4,
              fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}