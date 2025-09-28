
class MedicalHistory {
  final String id;
  final String patientId;
  final String consultationId;
  final DateTime dateCreated;
  final String chiefComplaint;
  final String presentIllnessHistory;
  final Map<String, dynamic> vitalSigns;
  final List<String> symptoms;
  final List<String> medicalBackground;
  final List<String> allergies;
  final List<String> medications;
  final String socialHistory;
  final String familyHistory;
  final String reviewOfSystems;
  final int triageLevel;
  final String riskFactors;
  final Map<String, dynamic> patientData;
  final bool isEncrypted;
  final String digitalSignature;

  const MedicalHistory({
    required this.id,
    required this.patientId,
    required this.consultationId,
    required this.dateCreated,
    required this.chiefComplaint,
    required this.presentIllnessHistory,
    required this.vitalSigns,
    required this.symptoms,
    required this.medicalBackground,
    required this.allergies,
    required this.medications,
    required this.socialHistory,
    required this.familyHistory,
    required this.reviewOfSystems,
    required this.triageLevel,
    required this.riskFactors,
    required this.patientData,
    this.isEncrypted = true,
    this.digitalSignature = '',
  });

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      consultationId: json['consultationId'] as String,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
      chiefComplaint: json['chiefComplaint'] as String,
      presentIllnessHistory: json['presentIllnessHistory'] as String,
      vitalSigns: Map<String, dynamic>.from(json['vitalSigns'] ?? {}),
      symptoms: List<String>.from(json['symptoms'] ?? []),
      medicalBackground: List<String>.from(json['medicalBackground'] ?? []),
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: List<String>.from(json['medications'] ?? []),
      socialHistory: json['socialHistory'] as String? ?? '',
      familyHistory: json['familyHistory'] as String? ?? '',
      reviewOfSystems: json['reviewOfSystems'] as String? ?? '',
      triageLevel: json['triageLevel'] as int? ?? 3,
      riskFactors: json['riskFactors'] as String? ?? '',
      patientData: Map<String, dynamic>.from(json['patientData'] ?? {}),
      isEncrypted: json['isEncrypted'] as bool? ?? true,
      digitalSignature: json['digitalSignature'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'consultationId': consultationId,
      'dateCreated': dateCreated.toIso8601String(),
      'chiefComplaint': chiefComplaint,
      'presentIllnessHistory': presentIllnessHistory,
      'vitalSigns': vitalSigns,
      'symptoms': symptoms,
      'medicalBackground': medicalBackground,
      'allergies': allergies,
      'medications': medications,
      'socialHistory': socialHistory,
      'familyHistory': familyHistory,
      'reviewOfSystems': reviewOfSystems,
      'triageLevel': triageLevel,
      'riskFactors': riskFactors,
      'patientData': patientData,
      'isEncrypted': isEncrypted,
      'digitalSignature': digitalSignature,
    };
  }

  String get formattedDocument {
    return '''
═══════════════════════════════════════════════════════════════
                    HISTORIA CLÍNICA DIGITAL
                          PROMEVI - 2025
═══════════════════════════════════════════════════════════════

DATOS DE IDENTIFICACIÓN
───────────────────────────────────────────────────────────────
• Nombre: ${patientData['name'] ?? 'No especificado'}
• Edad: ${patientData['age'] ?? 'No especificado'} años
• Género: ${patientData['gender'] ?? 'No especificado'}
• EPS: ${patientData['eps'] ?? 'No especificado'}
• Fecha de consulta: ${_formatDate(dateCreated)}
• ID Consulta: $consultationId

MOTIVO DE CONSULTA
───────────────────────────────────────────────────────────────
$chiefComplaint

HISTORIA DE LA ENFERMEDAD ACTUAL
───────────────────────────────────────────────────────────────
$presentIllnessHistory

SÍNTOMAS REPORTADOS
───────────────────────────────────────────────────────────────
${symptoms.isNotEmpty ? symptoms.map((s) => '• $s').join('\n') : '• No especificados'}

ANTECEDENTES MÉDICOS
───────────────────────────────────────────────────────────────
• Enfermedades crónicas: ${medicalBackground.isNotEmpty ? medicalBackground.join(', ') : 'Ninguna reportada'}
• Alergias: ${allergies.isNotEmpty ? allergies.join(', ') : 'Ninguna reportada'}
• Medicamentos actuales: ${medications.isNotEmpty ? medications.join(', ') : 'Ninguno reportado'}

FACTORES DE RIESGO
───────────────────────────────────────────────────────────────
$riskFactors

SIGNOS VITALES
───────────────────────────────────────────────────────────────
${_formatVitalSigns()}

CLASIFICACIÓN DE TRIAGE
───────────────────────────────────────────────────────────────
• Nivel de urgencia: $triageLevel - ${_getTriageLevelName()}
• Tiempo máximo de espera: ${_getMaxWaitTime()}

REVISIÓN POR SISTEMAS
───────────────────────────────────────────────────────────────
$reviewOfSystems

───────────────────────────────────────────────────────────────
Documento generado automáticamente por PROMEVI
Fecha: ${_formatDate(DateTime.now())}
Cumple con Ley 1581/2012 y Resolución 2654/2019

Firma digital: $digitalSignature
═══════════════════════════════════════════════════════════════
''';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatVitalSigns() {
    if (vitalSigns.isEmpty) return '• No registrados';

    final List<String> formatted = [];
    vitalSigns.forEach((key, value) {
      formatted.add('• $key: $value');
    });
    return formatted.join('\n');
  }

  String _getTriageLevelName() {
    switch (triageLevel) {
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

  String _getMaxWaitTime() {
    switch (triageLevel) {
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

  MedicalHistory copyWith({
    String? id,
    String? patientId,
    String? consultationId,
    DateTime? dateCreated,
    String? chiefComplaint,
    String? presentIllnessHistory,
    Map<String, dynamic>? vitalSigns,
    List<String>? symptoms,
    List<String>? medicalBackground,
    List<String>? allergies,
    List<String>? medications,
    String? socialHistory,
    String? familyHistory,
    String? reviewOfSystems,
    int? triageLevel,
    String? riskFactors,
    Map<String, dynamic>? patientData,
    bool? isEncrypted,
    String? digitalSignature,
  }) {
    return MedicalHistory(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      consultationId: consultationId ?? this.consultationId,
      dateCreated: dateCreated ?? this.dateCreated,
      chiefComplaint: chiefComplaint ?? this.chiefComplaint,
      presentIllnessHistory: presentIllnessHistory ?? this.presentIllnessHistory,
      vitalSigns: vitalSigns ?? this.vitalSigns,
      symptoms: symptoms ?? this.symptoms,
      medicalBackground: medicalBackground ?? this.medicalBackground,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      socialHistory: socialHistory ?? this.socialHistory,
      familyHistory: familyHistory ?? this.familyHistory,
      reviewOfSystems: reviewOfSystems ?? this.reviewOfSystems,
      triageLevel: triageLevel ?? this.triageLevel,
      riskFactors: riskFactors ?? this.riskFactors,
      patientData: patientData ?? this.patientData,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      digitalSignature: digitalSignature ?? this.digitalSignature,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MedicalHistory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MedicalHistory(id: $id, patientId: $patientId, triageLevel: $triageLevel)';
  }
}

enum DocumentType {
  medicalHistory,
  prescription,
  incapacity,
  followUp,
  education,
}

class MedicalDocument {
  final String id;
  final String patientId;
  final String consultationId;
  final DocumentType type;
  final String title;
  final String content;
  final DateTime dateCreated;
  final String createdBy;
  final bool isValid;
  final String digitalSignature;
  final Map<String, dynamic> metadata;

  const MedicalDocument({
    required this.id,
    required this.patientId,
    required this.consultationId,
    required this.type,
    required this.title,
    required this.content,
    required this.dateCreated,
    required this.createdBy,
    this.isValid = true,
    this.digitalSignature = '',
    this.metadata = const {},
  });

  factory MedicalDocument.fromJson(Map<String, dynamic> json) {
    return MedicalDocument(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      consultationId: json['consultationId'] as String,
      type: DocumentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DocumentType.medicalHistory,
      ),
      title: json['title'] as String,
      content: json['content'] as String,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
      createdBy: json['createdBy'] as String,
      isValid: json['isValid'] as bool? ?? true,
      digitalSignature: json['digitalSignature'] as String? ?? '',
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'consultationId': consultationId,
      'type': type.name,
      'title': title,
      'content': content,
      'dateCreated': dateCreated.toIso8601String(),
      'createdBy': createdBy,
      'isValid': isValid,
      'digitalSignature': digitalSignature,
      'metadata': metadata,
    };
  }
}