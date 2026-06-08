// ============================================================
// ARCHIVO: lib/services/cache_service.dart
// DESCRIPCIÓN: Caché para login offline y mensajes del chat
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'connectivity_service.dart';

class CacheService {
  static const String _userKey = 'user_cache';
  static const String _moodKey = 'mood_today';
  // Nota: _messagesKey fue removido porque ahora la llave es dinámica por usuario.

  // =====================================================
  // USER CACHE
  // =====================================================

  static Future<void> saveUser(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user));
    } catch (e) {
      debugPrint('Error guardando usuario en caché: $e');
    }
  }

  static Future<Map<String, dynamic>?> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_userKey);
      if (jsonString == null) return null;
      return jsonDecode(jsonString);
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
    } catch (e) {
      debugPrint('Error clearing user cache: $e');
    }
  }

  // =====================================================
  // LOGIN ONLINE + OFFLINE
  // =====================================================

  static Future<void> login({
    required BuildContext context,
    required String email,
    required String password,
    required Function(bool) setLoading,
  }) async {
    setLoading(true);

    try {
      final connected = await ConnectivityService.isConnected();

      // MODO OFFLINE — usar caché
      if (!connected) {
        final cachedUser = await loadUser();
        if (cachedUser != null && cachedUser['email'] == email) {
          debugPrint('LOGIN OFFLINE exitoso');
          _navigateByRole(context, cachedUser['role']);
          return;
        } else {
          throw 'Sin internet. Conéctate al menos una vez para guardar tus datos.';
        }
      }

      // MODO ONLINE — Firebase Auth
      final credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      final user = credential.user;
      if (user == null) throw 'Usuario no encontrado';

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) throw 'Perfil de usuario no configurado';

      final role = doc['role'] as String;

      // Guardar en caché para uso offline
      await saveUser({
        'uid': user.uid,
        'email': user.email,
        'role': role,
        'displayName': doc.data()?['displayName'] ?? '',
        'lastLogin': DateTime.now().toIso8601String(),
      });

      debugPrint('Caché de usuario actualizada');
      _navigateByRole(context, role);

    } catch (e) {
      debugPrint('Error login: $e');
      final msg = e.toString()
          .replaceAll('Exception:', '')
          .replaceAll('[firebase_auth/wrong-password]', 'Contraseña incorrecta.')
          .replaceAll('[firebase_auth/user-not-found]', 'Usuario no encontrado.')
          .replaceAll('[firebase_auth/invalid-email]', 'Correo inválido.');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFE24B4A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      setLoading(false);
    }
  }

  static void _navigateByRole(BuildContext context, String role) {
    if (role == 'patient') {
      Navigator.pushReplacementNamed(context, '/home-patient');
    } else {
      Navigator.pushReplacementNamed(context, '/dashboard-psychologist');
    }
  }

  // =====================================================
  // MENSAJES DEL CHAT
  // =====================================================

  static Future<void> saveMessages(String userId, List<Map<String, String>> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Máximo 50 mensajes en caché para no saturar memoria
      final toSave = messages.length > 50
          ? messages.sublist(messages.length - 50)
          : messages;
      // Ahora la llave es única para cada usuario
      await prefs.setString('chat_messages_$userId', jsonEncode(toSave));
    } catch (e) {
      debugPrint('Error guardando mensajes: $e');
    }
  }

  static Future<List<Map<String, String>>> loadMessages(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('chat_messages_$userId');
      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);
        return decoded.map((e) => Map<String, String>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error cargando mensajes: $e');
      return [];
    }
  }

  static Future<void> clearMessages(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('chat_messages_$userId');
    } catch (e) {
      debugPrint('Error clearing messages: $e');
    }
  }

  // =====================================================
  // ÁNIMO DEL DÍA
  // =====================================================

  static Future<void> saveMood(int index, String label) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      await prefs.setString(
          _moodKey, jsonEncode({'index': index, 'label': label, 'date': today}));
    } catch (e) {
      debugPrint('Error guardando ánimo: $e');
    }
  }

  static Future<Map<String, dynamic>?> loadTodayMood() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(_moodKey);
      if (encoded == null) return null;
      final data = jsonDecode(encoded);
      if (data['date'] == _todayKey()) return data;
      return null;
    } catch (e) {
      return null;
    }
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}