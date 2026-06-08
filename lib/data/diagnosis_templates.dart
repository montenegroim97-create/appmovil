import 'package:flutter/material.dart';

class DiagnosisTemplate {
  final String name;
  final String description;
  final IconData icon;

  const DiagnosisTemplate({
    required this.name,
    required this.description,
    required this.icon,
  });
}

const List<DiagnosisTemplate> diagnosisTemplates = [
  DiagnosisTemplate(
    name: 'Trastorno de ansiedad generalizada',
    description: 'Preocupación excesiva y persistente sobre múltiples áreas',
    icon: Icons.psychology,
  ),
  DiagnosisTemplate(
    name: 'Trastorno de pánico',
    description: 'Ataques de pánico recurrentes e inesperados',
    icon: Icons.heart_broken,
  ),
  DiagnosisTemplate(
    name: 'Fobia específica',
    description: 'Miedo intenso y persistente a un objeto o situación',
    icon: Icons.shield_outlined,
  ),
  DiagnosisTemplate(
    name: 'Trastorno de ansiedad social',
    description: 'Miedo intenso a situaciones sociales o de actuación',
    icon: Icons.groups,
  ),
  DiagnosisTemplate(
    name: 'Trastorno obsesivo-compulsivo',
    description: 'Obsesiones y/o compulsiones recurrentes',
    icon: Icons.autorenew,
  ),
  DiagnosisTemplate(
    name: 'Depresión mayor',
    description: 'Estado de ánimo deprimido persistente con pérdida de interés',
    icon: Icons.cloud,
  ),
  DiagnosisTemplate(
    name: 'Trastorno bipolar',
    description: 'Episodios alternantes de manía y depresión',
    icon: Icons.compare_arrows,
  ),
  DiagnosisTemplate(
    name: 'Trastorno de estrés postraumático',
    description: 'Reexperimentación de evento traumático con evitación',
    icon: Icons.flash_on,
  ),
  DiagnosisTemplate(
    name: 'Trastorno de adaptación',
    description: 'Síntomas emocionales o conductuales ante un estresor',
    icon: Icons.adjust,
  ),
  DiagnosisTemplate(
    name: 'Trastorno de la conducta alimentaria',
    description: 'Alteración en la alimentación con preocupación por el peso',
    icon: Icons.restaurant,
  ),
  DiagnosisTemplate(
    name: 'Trastorno por déficit de atención',
    description: 'Dificultad persistente para mantener la atención o controlar impulsos',
    icon: Icons.tips_and_updates,
  ),
  DiagnosisTemplate(
    name: 'Insomnio crónico',
    description: 'Dificultad persistente para iniciar o mantener el sueño',
    icon: Icons.bedtime,
  ),
  DiagnosisTemplate(
    name: 'Estrés académico',
    description: 'Síntomas relacionados con presión académica o rendimiento',
    icon: Icons.school,
  ),
  DiagnosisTemplate(
    name: 'Problemas de autoestima',
    description: 'Autopercepción negativa persistente',
    icon: Icons.favorite_border,
  ),
  DiagnosisTemplate(
    name: 'Duelo no resuelto',
    description: 'Reacción de duelo prolongada tras una pérdida',
    icon: Icons.heart_broken_outlined,
  ),
];
