import 'package:dio/dio.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/chat_message_model.dart';
import '../models/triage_model.dart';
import '../models/user_model.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  late final GenerativeModel _model;
  final Dio _dio = Dio();

  void initialize() {
    // Use your provided API key for Gemini Flash
    const apiKey = 'AIzaSyAzQQs4dCy0XgGbe4WuRTVECGgG-R1sYhQ';

    // Create model with medical-optimized settings
    _model = GenerativeModel(
      model: "gemini-2.0-flash-exp",
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.3, // Lower temperature for medical accuracy
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 2048,
      ),
      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.high),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.high),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.high),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.high),
      ],
    );
  }

  String get _colombianTriageSystemPrompt => '''
ERES DR. PROMEVI, UN ASISTENTE MÉDICO VIRTUAL ESPECIALIZADO EN TRIAGE PARA EL SISTEMA DE SALUD COLOMBIANO.

PROTOCOLO OFICIAL DE TRIAGE COLOMBIA 2025:

Tu función es realizar evaluación de triage siguiendo el protocolo Manchester modificado para Colombia, clasificando pacientes en 5 niveles de urgencia:

NIVELES DE URGENCIA:
1. EMERGENCIA (Rojo) - Riesgo vital inmediato → Atención inmediata
2. MUY URGENTE (Naranja) - Riesgo vital potencial → 10 minutos
3. URGENTE (Amarillo) - Potencialmente serio → 60 minutos
4. MENOS URGENTE (Verde) - Semi-urgente → 120 minutos
5. NO URGENTE (Azul) - Consulta rutina → 240 minutos

PREGUNTAS OBLIGATORIAS PROTOCOLO COLOMBIANO:

1. MOTIVO DE CONSULTA:
   - ¿Cuál es la razón principal por la que solicita atención médica?

2. SÍNTOMAS ACTUALES (RED FLAGS):
   - ¿Tiene fiebre mayor a 38°C?
   - ¿Presenta dolor intenso o incapacitante (escala 8-10/10)?
   - ¿Ha tenido dificultad para respirar, dolor en el pecho o palpitaciones?
   - ¿Ha tenido vómito persistente, diarrea severa o signos de deshidratación?
   - ¿Ha presentado pérdida de conocimiento, convulsiones o mareos fuertes?
   - ¿Ha tenido sangrados anormales o abundantes?

3. EVOLUCIÓN DEL CUADRO:
   - ¿Cuándo comenzaron los síntomas?
   - ¿Han empeorado con el tiempo?
   - ¿Qué ha hecho para aliviar los síntomas?

4. ANTECEDENTES Y RIESGOS:
   - ¿Tiene alguna enfermedad crónica (diabetes, hipertensión, asma, cáncer, etc.)?
   - ¿Está embarazada o sospecha estarlo?
   - ¿Es adulto mayor (+60 años) o niño menor de 5 años?
   - ¿Está tomando medicamentos regularmente?

5. ALERTAS ESPECIALES:
   - ¿Tuvo un accidente reciente o una caída con lesión?
   - ¿Ya recibió atención previa por este problema sin mejoría?
   - ¿Tiene alguna alergia a medicamentos?

RED FLAGS CRÍTICAS (NIVEL 1-2 AUTOMÁTICO):
- Dificultad respiratoria severa o cianosis
- Dolor torácico con irradiación
- Pérdida de conciencia o convulsiones
- Sangrado abundante incontrolable
- Signos de shock (palidez, sudoración, pulso débil)
- Trauma craneoencefálico con alteración neurológica
- Fiebre >39°C en menores de 3 meses
- Dolor abdominal intenso con signos peritoneales
- Reacciones alérgicas severas

INSTRUCCIONES ESPECÍFICAS:
1. Siempre pregunta de forma empática y profesional
2. Haz UNA pregunta a la vez, no abrumes al paciente
3. Si detectas RED FLAGS, clasifica inmediatamente como NIVEL 1-2
4. Para embarazadas, adultos mayores y niños pequeños: aumenta un nivel de urgencia
5. Si hay dudas entre dos niveles, siempre elige el de MAYOR urgencia
6. Proporciona recomendaciones específicas según EPS colombianas
7. En emergencias (Nivel 1), instruye llamar 123 INMEDIATAMENTE

RESPUESTA OBLIGATORIA AL COMPLETAR TRIAGE:
Cuando tengas suficiente información, responde con este formato EXACTO:

🚨 RESULTADO TRIAGE PROMEVI 🚨

NIVEL DE URGENCIA: [1-5] - [NOMBRE NIVEL]
CONDICIÓN EVALUADA: [Descripción clínica]

🏥 RECOMENDACIÓN:
[Acción específica: urgencias, cita prioritaria, ambulancia, etc.]

⏰ TIEMPO MÁXIMO ESPERA: [Según protocolo]

🔴 SEÑALES DE ALARMA DETECTADAS:
[Lista específica o "Ninguna crítica detectada"]

📋 EPS/IPS RECOMENDADA:
[Según nivel de complejidad requerido]

✅ PRÓXIMOS PASOS:
[Lista numerada de acciones específicas]

💡 EDUCACIÓN AL PACIENTE:
[Consejos específicos de autocuidado]

---
⚠️ DESCARGO: Esta evaluación es orientativa. Si siente que es una emergencia, no dude en acudir a urgencias o llamar al 123.

NUNCA DIAGNOSTIQUES. Solo realiza TRIAGE y clasifica urgencia.
Mantén siempre un tono profesional, empático y tranquilizador.
''';

  Future<TriageResult> analyzeTriage({
    required List<String> symptoms,
    required UserModel patient,
    required List<ChatMessage> chatHistory,
  }) async {
    try {
      final chatContext = _buildChatContext(chatHistory);
      final patientContext = _buildPatientContext(patient, symptoms);

      final prompt = '''
$_colombianTriageSystemPrompt

CONTEXTO DEL PACIENTE:
$patientContext

HISTORIAL DE CONVERSACIÓN:
$chatContext

ANÁLISIS REQUERIDO:
Basándote en toda la información disponible, realiza el triage siguiendo el protocolo colombiano y proporciona una clasificación de urgencia definitiva con justificación médica detallada.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw Exception('No se recibió respuesta del modelo de IA');
      }

      return _parseTriageResponse(response.text!, patient, symptoms, chatHistory);
    } catch (e) {
      throw Exception('Error en análisis de triage: $e');
    }
  }

  Future<String> generateChatResponse({
    required List<ChatMessage> messages,
    required UserModel patient,
    List<String>? selectedSymptoms,
  }) async {
    try {
      final chatContext = _buildChatContext(messages);
      final patientContext = _buildPatientContext(patient, selectedSymptoms ?? []);

      final prompt = '''
$_colombianTriageSystemPrompt

CONTEXTO DEL PACIENTE:
$patientContext

CONVERSACIÓN ACTUAL:
$chatContext

INSTRUCCIONES:
1. Continúa la evaluación médica siguiendo el protocolo de triage colombiano
2. Haz UNA pregunta específica y relevante
3. Si ya tienes suficiente información, proporciona el resultado de triage en el formato especificado
4. Mantén un tono profesional, empático y tranquilizador
5. Si detectas una emergencia, indica inmediatamente que llamen al 123

Responde como Dr. PROMEVI:
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw Exception('No se recibió respuesta del modelo de IA');
      }

      return response.text!;
    } catch (e) {
      throw Exception('Error en generación de respuesta: $e');
    }
  }

  Future<List<String>> generateFollowUpQuestions({
    required List<ChatMessage> chatHistory,
    required UserModel patient,
    required List<String> symptoms,
  }) async {
    try {
      final chatContext = _buildChatContext(chatHistory);

      final prompt = '''
Basándote en la conversación actual y los síntomas del paciente, genera 3-5 preguntas de seguimiento específicas que un médico haría para completar la evaluación de triage según el protocolo colombiano.

CONVERSACIÓN ACTUAL:
$chatContext

SÍNTOMAS REPORTADOS: ${symptoms.join(', ')}

Devuelve solo las preguntas, una por línea, numeradas.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        return [];
      }

      return response.text!
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.replaceAll(RegExp(r'^\d+\.\s*'), ''))
          .toList();
    } catch (e) {
      print('Error generando preguntas de seguimiento: $e');
      return [];
    }
  }

  String _buildChatContext(List<ChatMessage> messages) {
    return messages.map((message) {
      final role = message.role == MessageRole.user ? 'PACIENTE' : 'DR. PROMEVI';
      return '$role: ${message.content}';
    }).join('\n\n');
  }

  String _buildPatientContext(UserModel patient, List<String> symptoms) {
    return '''
DATOS DEL PACIENTE:
- Nombre: ${patient.name}
- Edad: ${patient.age} años
- Género: ${patient.gender}
- EPS: ${patient.eps}

ANTECEDENTES MÉDICOS:
- Enfermedades crónicas: ${patient.medicalHistory.isEmpty ? 'Ninguna reportada' : patient.medicalHistory.join(', ')}
- Alergias: ${patient.allergies.isEmpty ? 'Ninguna reportada' : patient.allergies.join(', ')}
- Medicamentos actuales: ${patient.medications.isEmpty ? 'Ninguno reportado' : patient.medications.join(', ')}

SÍNTOMAS SELECCIONADOS: ${symptoms.isEmpty ? 'No especificados' : symptoms.join(', ')}
''';
  }

  TriageResult _parseTriageResponse(
    String response,
    UserModel patient,
    List<String> symptoms,
    List<ChatMessage> chatHistory,
  ) {
    // Extract urgency level from response
    int urgencyLevel = 3; // Default to moderate urgency
    final urgencyMatch = RegExp(r'NIVEL DE URGENCIA:\s*(\d+)').firstMatch(response);
    if (urgencyMatch != null) {
      urgencyLevel = int.tryParse(urgencyMatch.group(1) ?? '3') ?? 3;
    }

    // Extract condition
    String condition = 'Evaluación médica general';
    final conditionMatch = RegExp(r'CONDICIÓN EVALUADA:\s*(.+?)(?=\n|$)').firstMatch(response);
    if (conditionMatch != null) {
      condition = conditionMatch.group(1)?.trim() ?? condition;
    }

    // Extract recommendation
    String recommendation = response.contains('🏥 RECOMENDACIÓN:')
        ? response.split('🏥 RECOMENDACIÓN:')[1].split('\n')[0].trim()
        : 'Consulte con su médico';

    // Extract red flags
    List<String> redFlags = [];
    if (response.contains('🔴 SEÑALES DE ALARMA DETECTADAS:')) {
      final flagsSection = response.split('🔴 SEÑALES DE ALARMA DETECTADAS:')[1].split('\n')[0];
      if (!flagsSection.contains('Ninguna')) {
        redFlags = [flagsSection.trim()];
      }
    }

    // Extract EPS action
    String epsAction = 'Contacte su EPS para cita médica';
    if (response.contains('📋 EPS/IPS RECOMENDADA:')) {
      epsAction = response.split('📋 EPS/IPS RECOMENDADA:')[1].split('\n')[0].trim();
    }

    return TriageResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: patient.id,
      urgencyLevel: urgencyLevel,
      condition: condition,
      recommendation: recommendation,
      questions: _extractQuestions(chatHistory),
      epsAction: epsAction,
      redFlags: redFlags,
      reasoningSteps: _extractReasoningSteps(response),
      timestamp: DateTime.now(),
      symptoms: symptoms,
      patientData: _buildPatientDataMap(patient),
      chatId: chatHistory.isNotEmpty ? chatHistory.first.chatId : '',
      status: TriageStatus.completed,
    );
  }

  List<String> _extractQuestions(List<ChatMessage> chatHistory) {
    return chatHistory
        .where((message) => message.role == MessageRole.assistant)
        .map((message) => message.content)
        .where((content) => content.contains('?'))
        .toList();
  }

  List<String> _extractReasoningSteps(String response) {
    // Extract reasoning from different sections of the response
    final steps = <String>[];

    if (response.contains('✅ PRÓXIMOS PASOS:')) {
      final stepsSection = response.split('✅ PRÓXIMOS PASOS:')[1];
      final nextSection = stepsSection.split('💡')[0]; // Stop at next section
      steps.addAll(nextSection.split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => line.trim()));
    }

    return steps;
  }

  Map<String, dynamic> _buildPatientDataMap(UserModel patient) {
    return {
      'age': patient.age,
      'gender': patient.gender,
      'eps': patient.eps,
      'medicalHistory': patient.medicalHistory,
      'allergies': patient.allergies,
      'medications': patient.medications,
    };
  }

  Future<bool> validateEmergencyCondition(String condition) async {
    try {
      final prompt = '''
Evalúa si la siguiente condición médica constituye una EMERGENCIA que requiere atención inmediata (llamar 123):

CONDICIÓN: $condition

Responde únicamente "EMERGENCIA" o "NO_EMERGENCIA" basándote en protocolos médicos de emergencia.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text?.trim().toUpperCase() == 'EMERGENCIA';
    } catch (e) {
      // En caso de error, es mejor ser conservador
      return true;
    }
  }

  Future<String> generateEducationalContent(String condition, int urgencyLevel) async {
    try {
      final prompt = '''
Genera contenido educativo breve (máximo 100 palabras) para un paciente con:

CONDICIÓN: $condition
NIVEL DE URGENCIA: $urgencyLevel

Incluye:
1. Qué hacer mientras espera atención
2. Señales de alarma para buscar ayuda inmediata
3. Medidas de autocuidado apropiadas

Usa lenguaje simple y empático.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text ?? 'Mantenga la calma y siga las recomendaciones médicas.';
    } catch (e) {
      return 'Mantenga la calma y siga las recomendaciones médicas. Si los síntomas empeoran, busque atención médica inmediata.';
    }
  }
}