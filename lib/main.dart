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
import 'screens/psychologist/patients_list_screen.dart';
import 'screens/psychologist/appointments_screen.dart';
import 'screens/psychologist/dashboard_psychologist_screen.dart';
import 'screens/psychologist/patients_list_screen.dart';
import 'screens/psychologist/appointments_screen.dart';
import 'screens/psychologist/psychologist_profile_screen.dart';
import 'screens/psychologist/alerts_screen.dart';
import 'screens/psychologist/link_patient_screen.dart';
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
  }

  runApp(const BridgeMindApp());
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
        '/emotion-record': (context) => const EmotionRecordScreen(),
        '/appointments-patient': (context) => const AppointmentsPatientScreen(),
        '/resources': (context) => const ResourcesScreen(),
        '/dashboard-psychologist': (context) => const DashboardPsychologist(),
        '/patients-list': (context) => const PatientsListScreen(),
        '/appointments': (context) => const AppointmentsScreen(),
        '/psychologist-profile': (context) => const PsychologistProfileScreen(),
        '/psychologist-alerts': (context) => const PsychologistAlertsScreen(),
        '/link-patient': (context) => const LinkPatientScreen(),
      },
    );
  }
}
