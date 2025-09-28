import 'package:flutter/material.dart';

class TriageResult {
  final String id;
  final String userId;
  final int urgencyLevel;
  final String condition;
  final String recommendation;
  final List<String> questions;
  final String epsAction;
  final List<String> redFlags;
  final List<String> reasoningSteps;
  final DateTime timestamp;
  final List<String> symptoms;
  final Map<String, dynamic> patientData;
  final String chatId;
  final TriageStatus status;

  const TriageResult({
    required this.id,
    required this.userId,
    required this.urgencyLevel,
    required this.condition,
    required this.recommendation,
    required this.questions,
    required this.epsAction,
    required this.redFlags,
    required this.reasoningSteps,
    required this.timestamp,
    required this.symptoms,
    required this.patientData,
    required this.chatId,
    required this.status,
  });

  factory TriageResult.fromJson(Map<String, dynamic> json) {
    return TriageResult(
      id: json['id'] as String,
      userId: json['userId'] as String,
      urgencyLevel: json['urgencyLevel'] as int,
      condition: json['condition'] as String,
      recommendation: json['recommendation'] as String,
      questions: List<String>.from(json['questions'] ?? []),
      epsAction: json['epsAction'] as String,
      redFlags: List<String>.from(json['redFlags'] ?? []),
      reasoningSteps: List<String>.from(json['reasoningSteps'] ?? []),
      timestamp: DateTime.parse(json['timestamp'] as String),
      symptoms: List<String>.from(json['symptoms'] ?? []),
      patientData: Map<String, dynamic>.from(json['patientData'] ?? {}),
      chatId: json['chatId'] as String,
      status: TriageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TriageStatus.pending,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'urgencyLevel': urgencyLevel,
      'condition': condition,
      'recommendation': recommendation,
      'questions': questions,
      'epsAction': epsAction,
      'redFlags': redFlags,
      'reasoningSteps': reasoningSteps,
      'timestamp': timestamp.toIso8601String(),
      'symptoms': symptoms,
      'patientData': patientData,
      'chatId': chatId,
      'status': status.name,
    };
  }

  TriageLevel get level => TriageLevel.fromUrgencyLevel(urgencyLevel);

  Color get urgencyColor {
    switch (urgencyLevel) {
      case 1:
        return Colors.red.shade900;
      case 2:
        return Colors.red.shade600;
      case 3:
        return Colors.orange.shade600;
      case 4:
        return Colors.yellow.shade700;
      case 5:
        return Colors.green.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String get urgencyText {
    switch (urgencyLevel) {
      case 1:
        return 'EMERGENCIA';
      case 2:
        return 'MUY URGENTE';
      case 3:
        return 'URGENTE';
      case 4:
        return 'MENOS URGENTE';
      case 5:
        return 'NO URGENTE';
      default:
        return 'EVALUACIÓN PENDIENTE';
    }
  }

  String get timeToTreatment {
    switch (urgencyLevel) {
      case 1:
        return 'Inmediato';
      case 2:
        return '10 minutos';
      case 3:
        return '60 minutos';
      case 4:
        return '120 minutos';
      case 5:
        return '240 minutos';
      default:
        return 'Por determinar';
    }
  }

  TriageResult copyWith({
    String? id,
    String? userId,
    int? urgencyLevel,
    String? condition,
    String? recommendation,
    List<String>? questions,
    String? epsAction,
    List<String>? redFlags,
    List<String>? reasoningSteps,
    DateTime? timestamp,
    List<String>? symptoms,
    Map<String, dynamic>? patientData,
    String? chatId,
    TriageStatus? status,
  }) {
    return TriageResult(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      condition: condition ?? this.condition,
      recommendation: recommendation ?? this.recommendation,
      questions: questions ?? this.questions,
      epsAction: epsAction ?? this.epsAction,
      redFlags: redFlags ?? this.redFlags,
      reasoningSteps: reasoningSteps ?? this.reasoningSteps,
      timestamp: timestamp ?? this.timestamp,
      symptoms: symptoms ?? this.symptoms,
      patientData: patientData ?? this.patientData,
      chatId: chatId ?? this.chatId,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TriageResult && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'TriageResult(id: $id, urgencyLevel: $urgencyLevel, condition: $condition)';
  }
}

enum TriageStatus {
  pending,
  inProgress,
  completed,
  followUpRequired,
  closed,
}

class TriageLevel {
  final int level;
  final String name;
  final String description;
  final Color color;
  final Duration maxWaitTime;

  const TriageLevel({
    required this.level,
    required this.name,
    required this.description,
    required this.color,
    required this.maxWaitTime,
  });

  static TriageLevel fromUrgencyLevel(int level) {
    switch (level) {
      case 1:
        return TriageLevel(
          level: 1,
          name: 'EMERGENCIA',
          description: 'Riesgo vital inmediato',
          color: Colors.red.shade900,
          maxWaitTime: Duration.zero,
        );
      case 2:
        return TriageLevel(
          level: 2,
          name: 'MUY URGENTE',
          description: 'Riesgo vital potencial',
          color: Colors.red.shade600,
          maxWaitTime: Duration(minutes: 10),
        );
      case 3:
        return TriageLevel(
          level: 3,
          name: 'URGENTE',
          description: 'Potencialmente serio',
          color: Colors.orange.shade600,
          maxWaitTime: Duration(hours: 1),
        );
      case 4:
        return TriageLevel(
          level: 4,
          name: 'MENOS URGENTE',
          description: 'Semi-urgente',
          color: Colors.yellow.shade700,
          maxWaitTime: Duration(hours: 2),
        );
      case 5:
        return TriageLevel(
          level: 5,
          name: 'NO URGENTE',
          description: 'Consulta de rutina',
          color: Colors.green.shade600,
          maxWaitTime: Duration(hours: 4),
        );
      default:
        return TriageLevel(
          level: 0,
          name: 'EVALUACIÓN PENDIENTE',
          description: 'Requiere evaluación',
          color: Colors.grey.shade600,
          maxWaitTime: Duration.zero,
        );
    }
  }

  static List<TriageLevel> get allLevels => [
        fromUrgencyLevel(1),
        fromUrgencyLevel(2),
        fromUrgencyLevel(3),
        fromUrgencyLevel(4),
        fromUrgencyLevel(5),
      ];
}