import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ConsultationService {
  static final ConsultationService _instance = ConsultationService._internal();
  factory ConsultationService() => _instance;
  ConsultationService._internal();

  List<Consultation> _consultations = [];
  List<Doctor> _availableDoctors = [];

  List<Consultation> get consultations => _consultations;
  List<Doctor> get availableDoctors => _availableDoctors;

  void initialize() {
    _loadSampleData();
  }

  void _loadSampleData() {
    // Sample doctors
    _availableDoctors = [
      Doctor(
        id: '1',
        name: 'Dr. Sarah Johnson',
        specialty: 'General Medicine',
        rating: 4.8,
        experience: '8 years',
        imageUrl: 'https://via.placeholder.com/150',
        isAvailable: true,
      ),
      Doctor(
        id: '2',
        name: 'Dr. Michael Chen',
        specialty: 'Cardiology',
        rating: 4.9,
        experience: '12 years',
        imageUrl: 'https://via.placeholder.com/150',
        isAvailable: true,
      ),
      Doctor(
        id: '3',
        name: 'Dr. Emily Rodriguez',
        specialty: 'Pediatrics',
        rating: 4.7,
        experience: '6 years',
        imageUrl: 'https://via.placeholder.com/150',
        isAvailable: false,
      ),
      Doctor(
        id: '4',
        name: 'Dr. David Wilson',
        specialty: 'Dermatology',
        rating: 4.6,
        experience: '10 years',
        imageUrl: 'https://via.placeholder.com/150',
        isAvailable: true,
      ),
    ];

    // Sample consultations
    _consultations = [
      Consultation(
        id: '1',
        doctorId: '1',
        doctorName: 'Dr. Sarah Johnson',
        specialty: 'General Medicine',
        scheduledTime: DateTime.now().add(const Duration(hours: 2)),
        status: ConsultationStatus.scheduled,
        type: ConsultationType.video,
        notes: 'Regular checkup and health assessment',
      ),
      Consultation(
        id: '2',
        doctorId: '2',
        doctorName: 'Dr. Michael Chen',
        specialty: 'Cardiology',
        scheduledTime: DateTime.now().add(const Duration(days: 1)),
        status: ConsultationStatus.scheduled,
        type: ConsultationType.video,
        notes: 'Heart health consultation',
      ),
    ];
  }

  List<Doctor> getAvailableDoctors() {
    return _availableDoctors.where((doctor) => doctor.isAvailable).toList();
  }

  List<Doctor> getDoctorsBySpecialty(String specialty) {
    return _availableDoctors.where((doctor) => 
      doctor.specialty.toLowerCase().contains(specialty.toLowerCase()) && 
      doctor.isAvailable
    ).toList();
  }

  Future<bool> scheduleConsultation({
    required String doctorId,
    required DateTime scheduledTime,
    required String notes,
    ConsultationType type = ConsultationType.video,
  }) async {
    try {
      Doctor? doctor = _availableDoctors.firstWhere(
        (d) => d.id == doctorId,
        orElse: () => throw Exception('Doctor not found'),
      );

      if (!doctor.isAvailable) {
        return false;
      }

      Consultation consultation = Consultation(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        doctorId: doctorId,
        doctorName: doctor.name,
        specialty: doctor.specialty,
        scheduledTime: scheduledTime,
        status: ConsultationStatus.scheduled,
        type: type,
        notes: notes,
      );

      _consultations.add(consultation);
      return true;
    } catch (e) {
      print('Error scheduling consultation: $e');
      return false;
    }
  }

  Future<bool> cancelConsultation(String consultationId) async {
    try {
      _consultations.removeWhere((c) => c.id == consultationId);
      return true;
    } catch (e) {
      print('Error canceling consultation: $e');
      return false;
    }
  }

  Future<bool> startConsultation(String consultationId) async {
    try {
      Consultation? consultation = _consultations.firstWhere(
        (c) => c.id == consultationId,
        orElse: () => throw Exception('Consultation not found'),
      );

      if (consultation.status != ConsultationStatus.scheduled) {
        return false;
      }

      consultation.status = ConsultationStatus.inProgress;
      return true;
    } catch (e) {
      print('Error starting consultation: $e');
      return false;
    }
  }

  Future<bool> endConsultation(String consultationId) async {
    try {
      Consultation? consultation = _consultations.firstWhere(
        (c) => c.id == consultationId,
        orElse: () => throw Exception('Consultation not found'),
      );

      consultation.status = ConsultationStatus.completed;
      return true;
    } catch (e) {
      print('Error ending consultation: $e');
      return false;
    }
  }

  List<Consultation> getUpcomingConsultations() {
    DateTime now = DateTime.now();
    return _consultations.where((c) => 
      c.scheduledTime.isAfter(now) && 
      c.status == ConsultationStatus.scheduled
    ).toList();
  }

  List<Consultation> getConsultationHistory() {
    return _consultations.where((c) => 
      c.status == ConsultationStatus.completed || 
      c.status == ConsultationStatus.cancelled
    ).toList();
  }
}

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String experience;
  final String imageUrl;
  final bool isAvailable;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.experience,
    required this.imageUrl,
    required this.isAvailable,
  });
}

class Consultation {
  final String id;
  final String doctorId;
  final String doctorName;
  final String specialty;
  final DateTime scheduledTime;
  ConsultationStatus status;
  final ConsultationType type;
  final String notes;

  Consultation({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.scheduledTime,
    required this.status,
    required this.type,
    required this.notes,
  });

  String get formattedTime {
    return DateFormat('MMM dd, yyyy - HH:mm').format(scheduledTime);
  }

  String get statusText {
    switch (status) {
      case ConsultationStatus.scheduled:
        return 'Scheduled';
      case ConsultationStatus.inProgress:
        return 'In Progress';
      case ConsultationStatus.completed:
        return 'Completed';
      case ConsultationStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get statusColor {
    switch (status) {
      case ConsultationStatus.scheduled:
        return Colors.blue;
      case ConsultationStatus.inProgress:
        return Colors.green;
      case ConsultationStatus.completed:
        return Colors.grey;
      case ConsultationStatus.cancelled:
        return Colors.red;
    }
  }
}

enum ConsultationStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
}

enum ConsultationType {
  video,
  phone,
  inPerson,
}
