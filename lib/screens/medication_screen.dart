import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Medication {
  final String id;
  final String name;
  final String dose;
  final DateTime scheduledTime;
  final Color color;
  bool taken;
  final String? notes;

  Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.scheduledTime,
    required this.color,
    this.taken = false,
    this.notes,
  });
}

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  final List<Medication> _medications = [];
  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.amber,
  ];

  @override
  void initState() {
    super.initState();
    // Add some sample medications
    _medications.addAll([
      Medication(
        id: '1',
        name: 'Aspirin',
        dose: '100mg',
        scheduledTime: DateTime.now().copyWith(hour: 9, minute: 0),
        color: Colors.blue,
        taken: true,
      ),
      Medication(
        id: '2',
        name: 'Lisinopril',
        dose: '20mg',
        scheduledTime: DateTime.now().copyWith(hour: 20, minute: 0),
        color: Colors.green,
        taken: false,
      ),
      Medication(
        id: '3',
        name: 'Metformin',
        dose: '500mg',
        scheduledTime: DateTime.now().add(const Duration(days: 1)).copyWith(hour: 9, minute: 0),
        color: Colors.orange,
        taken: false,
      ),
      Medication(
        id: '4',
        name: 'Atorvastatin',
        dose: '10mg',
        scheduledTime: DateTime.now().add(const Duration(days: 1)).copyWith(hour: 20, minute: 0),
        color: Colors.purple,
        taken: false,
      ),
    ]);
  }

  List<Medication> get _todayMedications {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    
    return _medications.where((med) {
      final medDate = DateTime(
        med.scheduledTime.year,
        med.scheduledTime.month,
        med.scheduledTime.day,
      );
      return medDate.isAtSameMomentAs(today) || 
             (medDate.isAtSameMomentAs(tomorrow) && med.scheduledTime.hour < 12);
    }).toList();
  }

  List<Medication> get _upcomingMedications {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    
    return _medications.where((med) {
      final medDate = DateTime(
        med.scheduledTime.year,
        med.scheduledTime.month,
        med.scheduledTime.day,
      );
      return medDate.isAfter(tomorrow) || 
             (medDate.isAtSameMomentAs(tomorrow) && med.scheduledTime.hour >= 12);
    }).toList();
  }

  void _addMedication() {
    showDialog(
      context: context,
      builder: (context) => _MedicationDialog(
        onSave: (medication) {
          setState(() {
            _medications.add(medication);
          });
        },
        colorOptions: _colorOptions,
      ),
    );
  }

  void _editMedication(Medication medication) {
    showDialog(
      context: context,
      builder: (context) => _MedicationDialog(
        medication: medication,
        onSave: (updatedMedication) {
          setState(() {
            final index = _medications.indexWhere((m) => m.id == medication.id);
            if (index != -1) {
              _medications[index] = updatedMedication;
            }
          });
        },
        colorOptions: _colorOptions,
      ),
    );
  }

  void _deleteMedication(Medication medication) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: const Text(
          'Delete Medication',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete ${medication.name}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _medications.removeWhere((m) => m.id == medication.id);
              });
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _toggleTaken(Medication medication) {
    setState(() {
      medication.taken = !medication.taken;
    });
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final medDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (medDate.isAtSameMomentAs(today)) {
      return DateFormat('h:mm a').format(dateTime);
    } else if (medDate.isAtSameMomentAs(today.add(const Duration(days: 1)))) {
      return 'Tomorrow ${DateFormat('h:mm a').format(dateTime)}';
    } else {
      return DateFormat('MMM d, h:mm a').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1419),
      body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Row(
              children: [
                  const Text(
                  'Medications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white, size: 28),
                    onPressed: _addMedication,
                  ),
              ],
            ),
            const SizedBox(height: 30),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_todayMedications.isNotEmpty) ...[
            const Text(
              'Today',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
                        ..._todayMedications.map((med) => _buildMedicationItem(med)),
            const SizedBox(height: 30),
                      ],
                      if (_upcomingMedications.isNotEmpty) ...[
            const Text(
              'Upcoming',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
                        ..._upcomingMedications.map((med) => _buildMedicationItem(med)),
                      ],
                      if (_medications.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 50),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.medication_liquid,
                                  size: 64,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No medications added',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap + to add a medication',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedicationItem(Medication medication) {
    return Dismissible(
      key: Key(medication.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(15),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) => _deleteMedication(medication),
      child: GestureDetector(
        onTap: () => _editMedication(medication),
        onLongPress: () => _toggleTaken(medication),
        child: Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
            color: const Color(0xFF1A2332),
        borderRadius: BorderRadius.circular(15),
            border: medication.taken ? Border.all(color: Colors.green, width: 2) : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                  color: medication.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
                child: Icon(Icons.medication, color: medication.color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                      medication.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                      '${medication.dose} - ${_formatTime(medication.scheduledTime)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    if (medication.notes != null && medication.notes!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          medication.notes!,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  medication.taken ? Icons.check_circle : Icons.circle_outlined,
                  color: medication.taken ? Colors.green : Colors.grey,
                ),
                onPressed: () => _toggleTaken(medication),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicationDialog extends StatefulWidget {
  final Medication? medication;
  final Function(Medication) onSave;
  final List<Color> colorOptions;

  const _MedicationDialog({
    this.medication,
    required this.onSave,
    required this.colorOptions,
  });

  @override
  State<_MedicationDialog> createState() => _MedicationDialogState();
}

class _MedicationDialogState extends State<_MedicationDialog> {
  late TextEditingController _nameController;
  late TextEditingController _doseController;
  late TextEditingController _notesController;
  late DateTime _selectedDateTime;
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medication?.name ?? '');
    _doseController = TextEditingController(text: widget.medication?.dose ?? '');
    _notesController = TextEditingController(text: widget.medication?.notes ?? '');
    _selectedDateTime = widget.medication?.scheduledTime ?? DateTime.now();
    _selectedColor = widget.medication?.color ?? widget.colorOptions[0];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00D9FF),
              onPrimary: Colors.black,
              surface: Color(0xFF1A2332),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
        builder: (context, child) {
          return Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF00D9FF),
                onPrimary: Colors.black,
                surface: Color(0xFF1A2332),
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );

      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _save() {
    if (_nameController.text.trim().isEmpty || _doseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final medication = Medication(
      id: widget.medication?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      dose: _doseController.text.trim(),
      scheduledTime: _selectedDateTime,
      color: _selectedColor,
      taken: widget.medication?.taken ?? false,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    widget.onSave(medication);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A2332),
      title: Text(
        widget.medication == null ? 'Add Medication' : 'Edit Medication',
        style: const TextStyle(color: Colors.white),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Medication Name',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF0F1419),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _doseController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Dose',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF0F1419),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectDateTime,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1419),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.grey),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat('MMM d, yyyy - h:mm a').format(_selectedDateTime),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Color',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: widget.colorOptions.map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: _selectedColor == color
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Notes (Optional)',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF0F1419),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('Save', style: TextStyle(color: Color(0xFF00D9FF))),
        ),
      ],
    );
  }
}
