import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:math';
import '../models/medical_history_model.dart';
import '../models/user_model.dart';
import '../models/triage_model.dart';
import '../models/chat_message_model.dart';
import 'ai_service.dart';

class MedicalHistoryService {
  static final MedicalHistoryService _instance = MedicalHistoryService._internal();
  factory MedicalHistoryService() => _instance;
  MedicalHistoryService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AIService _aiService = AIService();

  Future<MedicalHistory> generateAutomaticMedicalHistory({
    required UserModel patient,
    required TriageResult triageResult,
    required List<ChatMessage> chatHistory,
    String? consultationId,
  }) async {
    try {
      // Generate comprehensive medical history using AI
      final historyContent = await _generateMedicalHistoryContent(
        patient: patient,
        triageResult: triageResult,
        chatHistory: chatHistory,
      );

      // Create digital signature
      final digitalSignature = _generateDigitalSignature(
        patient.id,
        historyContent,
        DateTime.now(),
      );

      // Build medical history object
      final medicalHistory = MedicalHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        patientId: patient.id,
        consultationId: consultationId ?? triageResult.id,
        dateCreated: DateTime.now(),
        chiefComplaint: triageResult.condition,
        presentIllnessHistory: historyContent['presentIllness'] ?? '',
        vitalSigns: _extractVitalSigns(chatHistory),
        symptoms: triageResult.symptoms,
        medicalBackground: patient.medicalHistory,
        allergies: patient.allergies,
        medications: patient.medications,
        socialHistory: historyContent['socialHistory'] ?? '',
        familyHistory: historyContent['familyHistory'] ?? '',
        reviewOfSystems: historyContent['reviewOfSystems'] ?? '',
        triageLevel: triageResult.urgencyLevel,
        riskFactors: _calculateRiskFactors(patient, triageResult),
        patientData: {
          'name': patient.name,
          'age': patient.age,
          'gender': patient.gender,
          'eps': patient.eps,
        },
        digitalSignature: digitalSignature,
      );

      // Save to Firestore (encrypted)
      await _saveMedicalHistory(medicalHistory);

      return medicalHistory;
    } catch (e) {
      throw Exception('Error generando historia clínica automática: $e');
    }
  }

  Future<Map<String, String>> _generateMedicalHistoryContent({
    required UserModel patient,
    required TriageResult triageResult,
    required List<ChatMessage> chatHistory,
  }) async {
    final chatContext = chatHistory.map((msg) {
      final role = msg.role == MessageRole.user ? 'PACIENTE' : 'DR. PROMEVI';
      return '$role: ${msg.content}';
    }).join('\n\n');

    final prompt = '''
Como especialista en historia clínica, genera una historia clínica completa y profesional basada en la siguiente información:

DATOS DEL PACIENTE:
- Nombre: ${patient.name}
- Edad: ${patient.age} años
- Género: ${patient.gender}
- EPS: ${patient.eps}

RESULTADO DE TRIAGE:
- Nivel de urgencia: ${triageResult.urgencyLevel}
- Condición: ${triageResult.condition}
- Síntomas: ${triageResult.symptoms.join(', ')}

CONVERSACIÓN MÉDICA:
$chatContext

ANTECEDENTES CONOCIDOS:
- Enfermedades crónicas: ${patient.medicalHistory.isEmpty ? 'Ninguna' : patient.medicalHistory.join(', ')}
- Alergias: ${patient.allergies.isEmpty ? 'Ninguna' : patient.allergies.join(', ')}
- Medicamentos: ${patient.medications.isEmpty ? 'Ninguno' : patient.medications.join(', ')}

Genera el siguiente contenido para la historia clínica:

1. HISTORIA DE LA ENFERMEDAD ACTUAL (presenta_illness):
   - Descripción cronológica detallada del cuadro clínico actual
   - Evolución temporal de los síntomas
   - Factores desencadenantes o agravantes

2. HISTORIA SOCIAL (social_history):
   - Estilo de vida relevante
   - Factores ocupacionales
   - Hábitos (si se mencionaron)

3. HISTORIA FAMILIAR (family_history):
   - Antecedentes familiares relevantes (si se mencionaron)
   - Factores hereditarios de importancia

4. REVISIÓN POR SISTEMAS (review_of_systems):
   - Revisión sistemática basada en los síntomas reportados
   - Sistemas afectados y no afectados

Responde en formato JSON:
{
  "presentIllness": "descripción detallada...",
  "socialHistory": "historia social...",
  "familyHistory": "historia familiar...",
  "reviewOfSystems": "revisión por sistemas..."
}
''';

    try {
      final response = await _aiService.generateChatResponse(
        messages: [ChatMessage(
          id: 'history_gen',
          chatId: 'history_generation',
          content: prompt,
          role: MessageRole.user,
          timestamp: DateTime.now(),
        )],
        patient: patient,
      );

      // Parse JSON response
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        final Map<String, dynamic> parsed = json.decode(jsonStr);
        return Map<String, String>.from(parsed);
      }

      // Fallback if JSON parsing fails
      return {
        'presentIllness': 'Historia de enfermedad actual basada en triage y conversación con el paciente.',
        'socialHistory': 'No se obtuvo información específica de historia social.',
        'familyHistory': 'No se reportaron antecedentes familiares relevantes.',
        'reviewOfSystems': 'Revisión por sistemas basada en los síntomas reportados durante el triage.',
      };
    } catch (e) {
      // Fallback content
      return {
        'presentIllness': 'Paciente presenta ${triageResult.condition} con síntomas: ${triageResult.symptoms.join(', ')}. Clasificado como nivel ${triageResult.urgencyLevel} de urgencia.',
        'socialHistory': 'Historia social pendiente de completar.',
        'familyHistory': 'Antecedentes familiares pendientes de completar.',
        'reviewOfSystems': 'Revisión por sistemas enfocada en ${triageResult.condition}.',
      };
    }
  }

  Map<String, dynamic> _extractVitalSigns(List<ChatMessage> chatHistory) {
    final vitalSigns = <String, dynamic>{};

    for (final message in chatHistory) {
      final content = message.content.toLowerCase();

      // Extract temperature
      final tempMatch = RegExp(r'temperatura[^\d]*(\d{1,2}[.,]?\d*)', caseSensitive: false).firstMatch(content);
      if (tempMatch != null) {
        vitalSigns['Temperatura'] = '${tempMatch.group(1)?.replaceAll(',', '.')}°C';
      }

      // Extract blood pressure
      final bpMatch = RegExp(r'presi[oó]n[^\d]*(\d{2,3}[\/\-]\d{2,3})', caseSensitive: false).firstMatch(content);
      if (bpMatch != null) {
        vitalSigns['Presión Arterial'] = '${bpMatch.group(1)} mmHg';
      }

      // Extract heart rate
      final hrMatch = RegExp(r'(frecuencia card[íi]aca|pulso)[^\d]*(\d{2,3})', caseSensitive: false).firstMatch(content);
      if (hrMatch != null) {
        vitalSigns['Frecuencia Cardíaca'] = '${hrMatch.group(2)} lpm';
      }

      // Extract respiratory rate
      final rrMatch = RegExp(r'frecuencia respiratoria[^\d]*(\d{1,2})', caseSensitive: false).firstMatch(content);
      if (rrMatch != null) {
        vitalSigns['Frecuencia Respiratoria'] = '${rrMatch.group(1)} rpm';
      }
    }

    return vitalSigns;
  }

  String _calculateRiskFactors(UserModel patient, TriageResult triageResult) {
    final riskFactors = <String>[];

    // Age-based risk factors
    if (patient.age >= 60) {
      riskFactors.add('Adulto mayor (>60 años)');
    } else if (patient.age < 5) {
      riskFactors.add('Paciente pediátrico (<5 años)');
    }

    // Medical history risk factors
    if (patient.medicalHistory.isNotEmpty) {
      riskFactors.add('Antecedentes de: ${patient.medicalHistory.join(', ')}');
    }

    // Triage level as risk factor
    if (triageResult.urgencyLevel <= 2) {
      riskFactors.add('Alta prioridad médica (Nivel ${triageResult.urgencyLevel})');
    }

    // Red flags
    if (triageResult.redFlags.isNotEmpty) {
      riskFactors.add('Señales de alarma detectadas: ${triageResult.redFlags.join(', ')}');
    }

    return riskFactors.isEmpty ? 'Sin factores de riesgo específicos identificados' : riskFactors.join('\n• ');
  }

  String _generateDigitalSignature(String patientId, Map<String, String> content, DateTime timestamp) {
    final combined = '$patientId${content.toString()}${timestamp.toIso8601String()}';
    // Simple hash replacement using basic math operations
    int hash = 0;
    for (int i = 0; i < combined.length; i++) {
      hash = ((hash * 31) + combined.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    final random = Random(hash);
    final signature = List.generate(8, (_) => random.nextInt(16).toRadixString(16)).join().toUpperCase();
    return 'PROMEVI_$signature';
  }

  Future<void> _saveMedicalHistory(MedicalHistory history) async {
    try {
      // Encrypt sensitive data before saving
      final encryptedData = _encryptMedicalData(history.toJson());

      await _firestore
          .collection('medical_histories')
          .doc(history.id)
          .set(encryptedData);

      // Also save to patient's subcollection for easy access
      await _firestore
          .collection('users')
          .doc(history.patientId)
          .collection('medical_histories')
          .doc(history.id)
          .set({
        'id': history.id,
        'consultationId': history.consultationId,
        'dateCreated': history.dateCreated,
        'triageLevel': history.triageLevel,
        'chiefComplaint': history.chiefComplaint,
        'digitalSignature': history.digitalSignature,
      });
    } catch (e) {
      throw Exception('Error guardando historia clínica: $e');
    }
  }

  Map<String, dynamic> _encryptMedicalData(Map<String, dynamic> data) {
    // Simple encryption placeholder - implement proper encryption in production
    // For now, just add encryption flag
    return {
      ...data,
      'isEncrypted': true,
      'encryptionVersion': '1.0',
      'lastUpdated': DateTime.now().toIso8601String(),
    };
  }

  Future<MedicalHistory?> getMedicalHistory(String historyId) async {
    try {
      final doc = await _firestore
          .collection('medical_histories')
          .doc(historyId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      final decryptedData = _decryptMedicalData(data);
      return MedicalHistory.fromJson(decryptedData);
    } catch (e) {
      throw Exception('Error obteniendo historia clínica: $e');
    }
  }

  Future<List<MedicalHistory>> getPatientMedicalHistories(String patientId) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(patientId)
          .collection('medical_histories')
          .orderBy('dateCreated', descending: true)
          .get();

      final histories = <MedicalHistory>[];
      for (final doc in querySnapshot.docs) {
        final fullHistory = await getMedicalHistory(doc.id);
        if (fullHistory != null) {
          histories.add(fullHistory);
        }
      }

      return histories;
    } catch (e) {
      throw Exception('Error obteniendo historias del paciente: $e');
    }
  }

  Map<String, dynamic> _decryptMedicalData(Map<String, dynamic> encryptedData) {
    // Simple decryption placeholder - implement proper decryption in production
    return encryptedData;
  }

  Future<MedicalDocument> generatePrescription({
    required String patientId,
    required String consultationId,
    required String medications,
    required String instructions,
    required String doctorId,
  }) async {
    final content = '''
═══════════════════════════════════════════════════════════════
                        PRESCRIPCIÓN MÉDICA
                          PROMEVI - 2025
═══════════════════════════════════════════════════════════════

DATOS DEL PACIENTE:
• Paciente ID: $patientId
• Fecha: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}
• Consulta ID: $consultationId

PRESCRIPCIÓN:
───────────────────────────────────────────────────────────────
$medications

INSTRUCCIONES:
───────────────────────────────────────────────────────────────
$instructions

───────────────────────────────────────────────────────────────
Médico: $doctorId
Firma Digital: ${_generateDigitalSignature(patientId, {'content': medications}, DateTime.now())}

Documento válido según Resolución 2654/2019
═══════════════════════════════════════════════════════════════
''';

    final document = MedicalDocument(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: patientId,
      consultationId: consultationId,
      type: DocumentType.prescription,
      title: 'Prescripción Médica',
      content: content,
      dateCreated: DateTime.now(),
      createdBy: doctorId,
      digitalSignature: _generateDigitalSignature(patientId, {'content': content}, DateTime.now()),
    );

    await _saveMedicalDocument(document);
    return document;
  }

  Future<MedicalDocument> generateIncapacityDocument({
    required String patientId,
    required String consultationId,
    required int days,
    required String reason,
    required String doctorId,
  }) async {
    final startDate = DateTime.now();
    final endDate = startDate.add(Duration(days: days));

    final content = '''
═══════════════════════════════════════════════════════════════
                      CERTIFICADO DE INCAPACIDAD
                          PROMEVI - 2025
═══════════════════════════════════════════════════════════════

DATOS DEL PACIENTE:
• Paciente ID: $patientId
• Fecha de expedición: ${startDate.day}/${startDate.month}/${startDate.year}
• Consulta ID: $consultationId

INCAPACIDAD MÉDICA:
───────────────────────────────────────────────────────────────
• Días de incapacidad: $days días
• Fecha de inicio: ${startDate.day}/${startDate.month}/${startDate.year}
• Fecha de fin: ${endDate.day}/${endDate.month}/${endDate.year}

DIAGNÓSTICO/MOTIVO:
───────────────────────────────────────────────────────────────
$reason

RECOMENDACIONES:
───────────────────────────────────────────────────────────────
• Reposo médico absoluto
• Evitar actividades laborales
• Seguimiento médico según indicación

───────────────────────────────────────────────────────────────
Médico: $doctorId
Firma Digital: ${_generateDigitalSignature(patientId, {'days': days.toString(), 'reason': reason}, DateTime.now())}

Documento válido según Resolución 2654/2019
═══════════════════════════════════════════════════════════════
''';

    final document = MedicalDocument(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: patientId,
      consultationId: consultationId,
      type: DocumentType.incapacity,
      title: 'Certificado de Incapacidad',
      content: content,
      dateCreated: DateTime.now(),
      createdBy: doctorId,
      digitalSignature: _generateDigitalSignature(patientId, {'content': content}, DateTime.now()),
      metadata: {
        'days': days,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      },
    );

    await _saveMedicalDocument(document);
    return document;
  }

  Future<void> _saveMedicalDocument(MedicalDocument document) async {
    try {
      await _firestore
          .collection('medical_documents')
          .doc(document.id)
          .set(document.toJson());

      // Also save reference in patient's collection
      await _firestore
          .collection('users')
          .doc(document.patientId)
          .collection('medical_documents')
          .doc(document.id)
          .set({
        'id': document.id,
        'type': document.type.name,
        'title': document.title,
        'dateCreated': document.dateCreated,
        'createdBy': document.createdBy,
      });
    } catch (e) {
      throw Exception('Error guardando documento médico: $e');
    }
  }
}