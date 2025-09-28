import 'package:flutter/material.dart';

class Symptom {
  final String id;
  final String name;
  final String icon;
  final Color color;
  final String category;
  final int severity;
  final String description;
  final List<String> relatedConditions;

  const Symptom({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.category,
    required this.severity,
    required this.description,
    required this.relatedConditions,
  });

  factory Symptom.fromJson(Map<String, dynamic> json) {
    return Symptom(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      color: Color(json['color'] as int),
      category: json['category'] as String,
      severity: json['severity'] as int,
      description: json['description'] as String,
      relatedConditions: List<String>.from(json['relatedConditions'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color.value,
      'category': category,
      'severity': severity,
      'description': description,
      'relatedConditions': relatedConditions,
    };
  }

  Symptom copyWith({
    String? id,
    String? name,
    String? icon,
    Color? color,
    String? category,
    int? severity,
    String? description,
    List<String>? relatedConditions,
  }) {
    return Symptom(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      relatedConditions: relatedConditions ?? this.relatedConditions,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Symptom && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Symptom(id: $id, name: $name, severity: $severity)';
  }
}

enum SymptomCategory {
  neurological,
  cardiovascular,
  respiratory,
  gastrointestinal,
  musculoskeletal,
  dermatological,
  general,
  psychiatric,
  genitourinary,
  endocrine,
}

extension SymptomCategoryExtension on SymptomCategory {
  String get displayName {
    switch (this) {
      case SymptomCategory.neurological:
        return 'Neurológico';
      case SymptomCategory.cardiovascular:
        return 'Cardiovascular';
      case SymptomCategory.respiratory:
        return 'Respiratorio';
      case SymptomCategory.gastrointestinal:
        return 'Gastrointestinal';
      case SymptomCategory.musculoskeletal:
        return 'Musculoesquelético';
      case SymptomCategory.dermatological:
        return 'Dermatológico';
      case SymptomCategory.general:
        return 'General';
      case SymptomCategory.psychiatric:
        return 'Psiquiátrico';
      case SymptomCategory.genitourinary:
        return 'Genitourinario';
      case SymptomCategory.endocrine:
        return 'Endocrino';
    }
  }
}