class ActivityTemplate {
  final String title;
  final String description;
  final String type;
  final String? preset;
  final String? url;
  final bool evidence;

  const ActivityTemplate({
    required this.title,
    required this.description,
    required this.type,
    this.preset,
    this.url,
    this.evidence = false,
  });
}

const List<ActivityTemplate> activityTemplates = [
  // ── RESPIRACIÓN ──
  ActivityTemplate(
    title: 'Respiración 4-7-8',
    description: 'Inhala por la nariz durante 4 segundos, mantén el aire durante 7 segundos, exhala lentamente por la boca durante 8 segundos.',
    type: 'breathing',
    preset: '4-7-8',
  ),
  ActivityTemplate(
    title: 'Respiración de caja',
    description: 'Inhala 4 segundos, retén 4 segundos, exhala 4 segundos, espera 4 segundos. Repite el ciclo.',
    type: 'breathing',
    preset: 'box',
  ),
  ActivityTemplate(
    title: 'Respiración 4-4-4',
    description: 'Inhala 4 segundos, retén 4 segundos, exhala 4 segundos. Ideal para calmar la ansiedad rápidamente.',
    type: 'breathing',
    preset: '4-4-4',
  ),

  // ── RELAJACIÓN ──
  ActivityTemplate(
    title: 'Anclaje sensorial 5-4-3-2-1',
    description: 'Identifica 5 cosas que ves, 4 que puedes tocar, 3 que escuchas, 2 que hueles y 1 que saboreas.',
    type: 'relaxation',
    preset: '5-4-3-2-1',
  ),
  ActivityTemplate(
    title: 'Relajación muscular progresiva',
    description: 'Tensa y relaja cada grupo muscular desde los pies hasta la cabeza. Mantén cada tensión 5 segundos.',
    type: 'relaxation',
    preset: 'muscle',
  ),
  ActivityTemplate(
    title: 'Visualización positiva',
    description: 'Cierra los ojos e imagina un lugar seguro y tranquilo. Concéntrate en los detalles sensoriales del entorno.',
    type: 'relaxation',
    preset: 'visualization',
  ),

  // ── LECTURA ──
  ActivityTemplate(
    title: 'Lectura sobre ansiedad',
    description: 'Lee el artículo sobre técnicas de manejo de ansiedad. Reflexiona sobre qué técnicas puedes aplicar.',
    type: 'reading',
    url: 'https://bridgemind.app/recursos/ansiedad',
  ),
  ActivityTemplate(
    title: 'Diario de gratitud',
    description: 'Escribe 3 cosas por las que estás agradecido hoy. Pueden ser pequeñas o grandes.',
    type: 'reading',
  ),

  // ── PERSONALIZADA ──
  ActivityTemplate(
    title: 'Registro de emociones',
    description: 'Durante esta semana, registra tus emociones cada 3 horas usando la escala del 1 al 10.',
    type: 'custom',
    evidence: true,
  ),
  ActivityTemplate(
    title: 'Exposición gradual',
    description: 'Identifica una situación que te genera ansiedad. Divídela en pasos pequeños y enfréntalos de menor a mayor.',
    type: 'custom',
    evidence: true,
  ),
];
