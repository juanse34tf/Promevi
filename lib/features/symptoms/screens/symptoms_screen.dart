import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/routes.dart';
import '../../../core/models/symptom_model.dart';

class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({super.key});

  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  final List<String> selectedSymptoms = [];

  // Symptoms data based on the mockup
  final List<Symptom> symptoms = [
    Symptom(
      id: '1',
      name: 'Dolor de cabeza',
      icon: '🧠',
      color: AppTheme.neurologicalColor,
      category: 'neurological',
      severity: 2,
      description: 'Dolor en la cabeza o cuello',
      relatedConditions: ['Migraña', 'Tensión', 'Sinusitis'],
    ),
    Symptom(
      id: '2',
      name: 'Fiebre',
      icon: '🌡️',
      color: AppTheme.urgentOrange,
      category: 'general',
      severity: 3,
      description: 'Temperatura corporal elevada',
      relatedConditions: ['Infección', 'Virus', 'Bacteria'],
    ),
    Symptom(
      id: '3',
      name: 'Náusea',
      icon: '🤢',
      color: AppTheme.gastrointestinalColor,
      category: 'gastrointestinal',
      severity: 2,
      description: 'Sensación de malestar estomacal',
      relatedConditions: ['Gastritis', 'Intoxicación', 'Embarazo'],
    ),
    Symptom(
      id: '4',
      name: 'Fatiga',
      icon: '😴',
      color: AppTheme.generalColor,
      category: 'general',
      severity: 1,
      description: 'Sensación de cansancio extremo',
      relatedConditions: ['Anemia', 'Estrés', 'Infección'],
    ),
    Symptom(
      id: '5',
      name: 'Erupción',
      icon: '🤒',
      color: AppTheme.dermatologicalColor,
      category: 'dermatological',
      severity: 2,
      description: 'Cambios en la piel',
      relatedConditions: ['Alergia', 'Dermatitis', 'Infección'],
    ),
    Symptom(
      id: '6',
      name: 'Mareo',
      icon: '😵‍💫',
      color: AppTheme.neurologicalColor,
      category: 'neurological',
      severity: 2,
      description: 'Sensación de desequilibrio',
      relatedConditions: ['Vértigo', 'Presión baja', 'Deshidratación'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppTheme.homeGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildSymptomsTitle(),
              _buildSymptomsGrid(),
              _buildPreferencesSection(),
              _buildActionButtons(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          const Spacer(),

          // Greeting text
          Text(
            'Hello User,',
            style: GoogleFonts.openSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),

          const Spacer(),

          // Search icon
          const Icon(
            Icons.search,
            color: Colors.white,
            size: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomsTitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Text(
        'SÍNTOMAS',
        style: GoogleFonts.openSans(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildSymptomsGrid() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: symptoms.length,
          itemBuilder: (context, index) {
            final symptom = symptoms[index];
            final isSelected = selectedSymptoms.contains(symptom.id);

            return GestureDetector(
              onTap: () => _toggleSymptom(symptom.id),
              child: AnimatedContainer(
                duration: AppTheme.normalAnimation,
                decoration: AppTheme.symptomCardDecoration(
                  symptom.color,
                  isSelected: isSelected,
                ),
                child: Stack(
                  children: [
                    // Selection indicator
                    if (isSelected)
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),

                    // Content
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Emoji icon
                        Text(
                          symptom.icon,
                          style: const TextStyle(fontSize: 32),
                        ),

                        const SizedBox(height: 8),

                        // Symptom name
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            symptom.name,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.openSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    // Severity indicator
                    if (symptom.severity >= 3)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'CUÁL ES TU PREFERENCIA',
            style: GoogleFonts.openSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 20),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Chat button
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryBlue, AppTheme.lightBlue],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _startChat(context),
              borderRadius: BorderRadius.circular(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Iniciar chat',
                    style: GoogleFonts.openSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Video button
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.primaryBlue, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _startVideoCall(context),
              borderRadius: BorderRadius.circular(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.videocam_outlined,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Iniciar videollamada',
                    style: GoogleFonts.openSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _toggleSymptom(String symptomId) {
    setState(() {
      if (selectedSymptoms.contains(symptomId)) {
        selectedSymptoms.remove(symptomId);
      } else {
        selectedSymptoms.add(symptomId);
      }
    });
  }

  void _startChat(BuildContext context) {
    if (selectedSymptoms.isEmpty) {
      _showSelectSymptomsDialog(context);
      return;
    }

    // Create a new chat session ID
    final chatId = DateTime.now().millisecondsSinceEpoch.toString();

    // Navigate to chat with selected symptoms
    AppRoutes.goToChat(context, chatId);
  }

  void _startVideoCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.construction, color: AppTheme.warningOrange),
            const SizedBox(width: 8),
            const Text('Próximamente'),
          ],
        ),
        content: const Text(
          'Las videollamadas médicas estarán disponibles en una próxima actualización de PROMEVI.\n\n'
          'Por ahora puedes usar el chat médico para recibir atención inmediata.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startChat(context);
            },
            child: const Text('Iniciar Chat'),
          ),
        ],
      ),
    );
  }

  void _showSelectSymptomsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.infoBlue),
            const SizedBox(width: 8),
            const Text('Selecciona síntomas'),
          ],
        ),
        content: const Text(
          'Por favor selecciona al menos un síntoma para comenzar la evaluación médica.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}