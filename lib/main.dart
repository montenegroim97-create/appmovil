import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/patient/home_patient_screen.dart';
import 'screens/patient/chat_therapist_screen.dart';
import 'screens/patient/profile_patient_screen.dart';
import 'screens/patient/diary_screen.dart';
import 'screens/patient/exercises_screen.dart';
import 'screens/patient/emotion_record_screen.dart';
import 'screens/patient/appointments_patient_screen.dart';
import 'screens/patient/resources_screen.dart';
import 'screens/psychologist/appointments_screen.dart';
import 'screens/psychologist/dashboard_psychologist_screen.dart';
import 'screens/psychologist/patients_list_screen.dart';
import 'screens/psychologist/psychologist_profile_screen.dart';
import 'screens/psychologist/alerts_screen.dart';
import 'screens/psychologist/link_patient_screen.dart';
import 'screens/psychologist/patient_detail_screen.dart';
import 'screens/psychologist/chat_patient_screen.dart';
import 'screens/psychologist/emotion_history_screen.dart';
import 'screens/psychologist/create_task_screen.dart';
import 'screens/psychologist/patient_tasks_screen.dart';
import 'screens/psychologist/session_notes_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.initialize();
  } catch (e) {
    debugPrint("Error al inicializar: $e");
    runApp(FirebaseErrorApp(error: e.toString()));
    return;
  }

  runApp(const BridgeMindApp());
}

class FirebaseErrorApp extends StatelessWidget {
  final String error;
  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 64, color: Color(0xFFE24B4A)),
                const SizedBox(height: 16),
                const Text(
                  'Error de conexión',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'No se pudo conectar con Firebase. '
                  'Revisa tu conexión a internet e intenta de nuevo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => main(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BridgeMindApp extends StatelessWidget {
  const BridgeMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bridge Mind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C5FE6),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1040),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login-student': (context) => const LoginScreen(role: 'patient'),
        '/login-parent': (context) => const LoginScreen(role: 'psychologist'),
        '/home-patient': (context) => const HomePatientScreen(),
        '/chat-therapist': (context) => const ChatTherapistScreen(),
        '/profile-patient': (context) => const ProfilePatientScreen(),
        '/diary': (context) => const DiaryScreen(),
        '/exercises': (context) => const ExercisesScreen(),
        '/tasks': (context) => const ExercisesScreen(),
        '/emotion-record': (context) => const EmotionRecordScreen(),
        '/appointments-patient': (context) => const AppointmentsPatientScreen(),
        '/resources': (context) => const ResourcesScreen(),
        '/dashboard-psychologist': (context) => const DashboardPsychologist(),
        '/patients-list': (context) => const PatientsListScreen(),
        '/appointments': (context) => const AppointmentsScreen(),
        '/psychologist-profile': (context) => const PsychologistProfileScreen(),
        '/psychologist-alerts': (context) => const PsychologistAlertsScreen(),
        '/link-patient': (context) => const LinkPatientScreen(),
        '/patient-detail': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return PatientDetailScreen(patientId: a?['patientId'] ?? '');
        },
        '/chat-patient': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return ChatPatientScreen(patientId: a?['patientId'] ?? '', patientName: a?['patientName'] ?? '');
        },
        '/patient-emotions': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          final pid = a?['patientId'];
          final pname = a?['patientName'];
          if (pid != null) {
            return EmotionHistoryScreen(patientId: pid as String, patientName: (pname as String?) ?? '');
          }
          return const PatientsListScreen();
        },
        '/create-task': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return CreateTaskScreen(initialPatientId: a?['patientId'] as String?, initialPatientName: a?['patientName'] as String?);
        },
        '/patient-tasks': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return PatientTasksScreen(patientId: a?['patientId'] ?? '', patientName: a?['patientName'] ?? '');
        },
        '/session-notes': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return SessionNotesScreen(patientId: a?['patientId'] ?? '', patientName: a?['patientName'] ?? '');
        },
        '/appointment-detail': (context) {
          final a = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return AppointmentDetailScreen(appointmentId: a?['appointmentId'] ?? '');
        },
      },
    );
  }
}
