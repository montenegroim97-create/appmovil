import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool _showForm = false;
  final _observationsController = TextEditingController();

  String? _selectedPatientId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _modality = 'presencial';
  bool _isSaving = false;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  @override
  void dispose() {
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _saveAppointment() async {
    if (_selectedPatientId == null ||
        _selectedDate == null ||
        _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Completa todos los campos requeridos'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    // Get patient name
    final patientDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_selectedPatientId)
        .get();
    final patientName = patientDoc.data()?['displayName'] ??
        patientDoc.data()?['email']?.toString().split('@')[0] ??
        'Paciente';

    await FirebaseFirestore.instance
        .collection('appointments')
        .add({
      'psychologistId': user.uid,
      'patientId': _selectedPatientId,
      'patientName': patientName,
      'dateTime': Timestamp.fromDate(dateTime),
      'modality': _modality,
      'observations': _observationsController.text.trim(),
      'status': 'scheduled',
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Cita agendada correctamente'),
        backgroundColor: _sage,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );

    setState(() {
      _showForm = false;
      _isSaving = false;
      _selectedPatientId = null;
      _selectedDate = null;
      _selectedTime = null;
      _observationsController.clear();
    });
  }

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
              color: _dark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Citas',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _dark),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(
                _showForm ? Icons.close_rounded : Icons.add_rounded,
                color: _dark,
                size: 28,
              ),
              onPressed: () =>
                  setState(() => _showForm = !_showForm),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.fastOutSlowIn,
            height: _showForm ? null : 0,
            child: _showForm
                ? Container(
                    margin:
                        const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4EC),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text('Nueva cita',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _dark)),
                        const SizedBox(height: 16),

                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .where('psychologistId',
                                  isEqualTo: user?.uid)
                              .where('role', isEqualTo: 'patient')
                              .snapshots(),
                          builder: (context, snapshot) {
                            debugPrint('===== FIRESTORE DIAGNOSTIC =====');
                            debugPrint('Collection: users (dropdown)');
                            debugPrint('State: ${snapshot.connectionState}');
                            debugPrint('HasError: ${snapshot.hasError}');
                            debugPrint('Error: ${snapshot.error}');
                            debugPrint('HasData: ${snapshot.hasData}');
                            debugPrint('Docs: ${snapshot.data?.docs.length}');
                            debugPrint('UserUID: ${FirebaseAuth.instance.currentUser?.uid}');
                            debugPrint('================================');

                            if (snapshot.hasError) {
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Error al cargar pacientes',
                                        style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final patients =
                                snapshot.data?.docs ?? [];
                            return DropdownButtonFormField<String>(
                              initialValue: _selectedPatientId,
                              hint: const Text('Paciente',
                                  style: TextStyle(fontSize: 14)),
                              items: patients.map((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>;
                                final name =
                                    data['displayName'] ??
                                        data['email']
                                            ?.toString()
                                            .split('@')[0] ??
                                        'Paciente';
                                return DropdownMenuItem(
                                  value: doc.id,
                                  child: Text(name),
                                );
                              }).toList(),
                              onChanged: (v) => setState(
                                  () => _selectedPatientId = v),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final date =
                                      await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now()
                                        .add(const Duration(
                                            days: 1)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(
                                        const Duration(
                                            days: 365)),
                                  );
                                  if (date != null) {
                                    setState(() =>
                                        _selectedDate = date);
                                  }
                                },
                                child: _inputBox(
                                  _selectedDate != null
                                      ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                      : 'Fecha',
                                  Icons.calendar_today,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  final time =
                                      await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now(),
                                  );
                                  if (time != null) {
                                    setState(() =>
                                        _selectedTime = time);
                                  }
                                },
                                child: _inputBox(
                                  _selectedTime != null
                                      ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
                                      : 'Hora',
                                  Icons.access_time,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _modalityChip('presencial', 'Presencial'),
                            const SizedBox(width: 8),
                            _modalityChip('online', 'En línea'),
                          ],
                        ),

                        const SizedBox(height: 12),
                        TextField(
                          controller: _observationsController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Observaciones...',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : _saveAppointment,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _dark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child:
                                        CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                : const Text('Agendar cita',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('psychologistId', isEqualTo: user?.uid)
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
                        color: _sage),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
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
                                color: Colors.black
                                    .withValues(alpha: 0.03),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Text('📅',
                              style:
                                  TextStyle(fontSize: 48)),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Sin citas agendadas',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _dark),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Agrega tu primera cita con el botón "+"',
                          style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF888780)),
                        ),
                      ],
                    ),
                  );
                }

                final now = DateTime.now();
                return ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data =
                        doc.data() as Map<String, dynamic>;
                    final ts = data['dateTime'] as Timestamp?;
                    final dt = ts?.toDate() ?? DateTime.now();
                    final isToday = dt.day == now.day &&
                        dt.month == now.month &&
                        dt.year == now.year;

                    return GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(
                        context,
                        '/appointment-detail',
                        arguments: {
                          'appointmentId': doc.id
                        },
                      ),
                      child: Container(
                        margin:
                            const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(16),
                          border: Border.all(
                            color: isToday
                                ? _sage
                                : const Color(0xFFE8E6E0),
                            width: isToday ? 1.5 : 1,
                          ),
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
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isToday
                                        ? 'Hoy'
                                        : '${dt.day}/${dt.month}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isToday
                                          ? const Color(
                                              0xFF2E6B43)
                                          : const Color(
                                              0xFF888780),
                                    ),
                                  ),
                                  Text(
                                    '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight:
                                            FontWeight.bold,
                                        color: _dark),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['patientName'] ??
                                        'Paciente',
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight:
                                            FontWeight.w600,
                                        color: _dark),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        data['modality'] ==
                                                'online'
                                            ? Icons
                                                .videocam_outlined
                                            : Icons
                                                .location_on_outlined,
                                        size: 13,
                                        color: const Color(
                                            0xFF888780),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        data['modality'] ==
                                                'online'
                                            ? 'Videollamada'
                                            : 'Presencial',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color:
                                                Color(0xFF888780)),
                                      ),
                                      if (data['status'] ==
                                          'cancelled')
                                        const Text(
                                          ' · Cancelada',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  Color(0xFFE24B4A)),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                                Icons
                                    .arrow_forward_ios_rounded,
                                size: 14,
                                color: Color(0xFFB4B2A9)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _modalityChip(String value, String label) {
    final selected = _modality == value;
    return GestureDetector(
      onTap: () => setState(() => _modality = value),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _sage : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? const Color(0xFF50765D)
                : const Color(0xFFE6E5E0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? _dark : const Color(0xFF6E6D66)),
        ),
      ),
    );
  }

  Widget _inputBox(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF888780)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 14,
                  color: text.contains('/') || text.contains(':')
                      ? _dark
                      : const Color(0xFFB4B2A9)),
            ),
          ),
        ],
      ),
    );
  }
}

class AppointmentDetailScreen extends StatefulWidget {
  final String appointmentId;

  const AppointmentDetailScreen(
      {super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState
    extends State<AppointmentDetailScreen> {
  Map<String, dynamic>? _appointment;
  bool _loading = true;

  static const Color _sage = Color(0xFFB7D3C0);
  static const Color _dark = Color(0xFF1A1040);

  @override
  void initState() {
    super.initState();
    _loadAppointment();
  }

  Future<void> _loadAppointment() async {
    final doc = await FirebaseFirestore.instance
        .collection('appointments')
        .doc(widget.appointmentId)
        .get();

    if (!mounted) return;
    setState(() {
      _appointment = doc.data();
      _loading = false;
    });
  }

  Future<void> _cancel() async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(widget.appointmentId)
        .update({'status': 'cancelled'});

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Detalle de cita',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _dark)),
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: _sage))
          : _appointment == null
              ? const Center(child: Text('Cita no encontrada'))
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: _sage,
                          borderRadius:
                              BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            const Text('📅',
                                style: TextStyle(
                                    fontSize: 40)),
                            const SizedBox(height: 12),
                            Text(
                              _appointment!['patientName'] ??
                                  'Paciente',
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _dark),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatDate(_appointment!['dateTime']
                                  as Timestamp?),
                              style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xBB1A1040)),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withValues(alpha: 0.3),
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: Text(
                                _appointment!['modality'] ==
                                        'online'
                                    ? 'En línea'
                                    : 'Presencial',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _dark),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if ((_appointment!['observations']
                              as String? ??
                          '')
                          .isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('Observaciones',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _dark)),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          child: Text(
                            _appointment!['observations'] ??
                                '',
                            style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF5A5954),
                                height: 1.5),
                          ),
                        ),
                      ],

                      const Spacer(),

                      if (_appointment!['status'] !=
                          'cancelled')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _cancel,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFFCEBEB),
                              foregroundColor:
                                  const Color(0xFFE24B4A),
                              padding: const EdgeInsets
                                  .symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: const Text(
                                'Cancelar cita',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.w600)),
                          ),
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  String _formatDate(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo'
    ];
    final months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre',
      'diciembre'
    ];
    final hour =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '${days[dt.weekday - 1]}, ${dt.day} de ${months[dt.month - 1]} · $hour';
  }
}
