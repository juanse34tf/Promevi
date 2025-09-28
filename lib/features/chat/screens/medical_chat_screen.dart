import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/models/chat_message_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/ai_service.dart';

class MedicalChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const MedicalChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  ConsumerState<MedicalChatScreen> createState() => _MedicalChatScreenState();
}

class _MedicalChatScreenState extends ConsumerState<MedicalChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> messages = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _addInitialMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addInitialMessage() {
    final initialMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: widget.chatId,
      content: '¡Hola! Soy Dr. PROMEVI, su asistente médico virtual especializado en triage.\n\n'
               'Voy a hacerle algunas preguntas para evaluar su situación médica siguiendo el protocolo médico colombiano.\n\n'
               '¿Cuál es la razón principal por la que necesita atención médica hoy?',
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(initialMessage);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildDisclaimerBanner(),
          Expanded(child: _buildMessagesList()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_ios),
      ),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.medical_services,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dr. PROMEVI',
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade900,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Especialista en Triage • En línea',
                      style: GoogleFonts.openSans(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => _showChatInfo(context),
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
  }

  Widget _buildDisclaimerBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warningOrange.withOpacity(0.1),
        border: Border.all(color: AppTheme.warningOrange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.warningOrange,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Esta evaluación es orientativa. En emergencias llame al 123',
              style: GoogleFonts.openSans(
                fontSize: 12,
                color: AppTheme.warningOrange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && isLoading) {
          return _buildTypingIndicator();
        }

        final message = messages[index];
        return _buildMessageBubble(message);
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isFromUser;
    final isTriageResult = message.isTriageResult;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            // Dr. PROMEVI avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.medical_services,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Message bubble
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: isUser
                  ? AppTheme.userMessageDecoration
                  : (isTriageResult
                      ? _buildTriageResultDecoration(message.triageData!.urgencyLevel)
                      : AppTheme.assistantMessageDecoration),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isTriageResult && message.triageData != null)
                    _buildTriageResultContent(message.triageData!)
                  else
                    Text(
                      message.content,
                      style: GoogleFonts.openSans(
                        fontSize: 14,
                        color: isUser ? Colors.white : Colors.black87,
                        height: 1.4,
                      ),
                    ),

                  const SizedBox(height: 8),

                  // Timestamp
                  Text(
                    _formatTime(message.timestamp),
                    style: GoogleFonts.openSans(
                      fontSize: 11,
                      color: isUser
                          ? Colors.white.withOpacity(0.8)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (isUser) ...[
            const SizedBox(width: 8),
            // User avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.grey,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTriageResultContent(dynamic triageResult) {
    // This would use the actual TriageResult model
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.emergencyRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.emergencyRed),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.medical_services, color: AppTheme.emergencyRed),
                  const SizedBox(width: 8),
                  Text(
                    'RESULTADO DE TRIAGE',
                    style: GoogleFonts.openSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.emergencyRed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Nivel de Urgencia: EMERGENCIA (Nivel 1)\n'
                'Recomendación: LLAMAR 123 INMEDIATAMENTE\n'
                'Tiempo de atención: Inmediato',
                style: GoogleFonts.openSans(
                  fontSize: 12,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Basándome en los síntomas descritos, recomiendo atención médica urgente. '
          'No espere y acuda a urgencias inmediatamente.',
          style: GoogleFonts.openSans(
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        // Medical consultation option
        _buildVirtualDoctorOption(),
      ],
    );
  }

  BoxDecoration _buildTriageResultDecoration(int urgencyLevel) {
    return BoxDecoration(
      color: AppTheme.getUrgencyColor(urgencyLevel).withOpacity(0.1),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomLeft: Radius.circular(4),
        bottomRight: Radius.circular(20),
      ),
      border: Border.all(
        color: AppTheme.getUrgencyColor(urgencyLevel),
        width: 2,
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.medical_services,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.assistantMessageDecoration,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Dr. PROMEVI está escribiendo',
                  style: GoogleFonts.openSans(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Describe tus síntomas...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: AppTheme.primaryBlue),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isLoading ? null : _sendMessage,
                borderRadius: BorderRadius.circular(24),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty || isLoading) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: widget.chatId,
      content: messageText,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(userMessage);
      isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // Call real AI service
    _callRealAIService();
  }

  void _callRealAIService() async {
    try {
      // Create a mock patient for testing (in real app this would come from user data)
      final mockPatient = UserModel(
        id: 'test-user-id',
        email: 'test@promevi.com',
        name: 'User Paciente',
        age: 35,
        gender: 'Femenino',
        eps: 'Sura EPS',
        medicalHistory: [],
        allergies: [],
        medications: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final aiService = AIService();

      // Extract symptoms from chat history if any
      final symptoms = messages
          .where((m) => m.isFromUser)
          .map((m) => m.content)
          .toList();

      final response = await aiService.generateChatResponse(
        messages: messages,
        patient: mockPatient,
        selectedSymptoms: symptoms,
      );

      if (!mounted) return;

      final assistantMessage = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        chatId: widget.chatId,
        content: response,
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      setState(() {
        messages.add(assistantMessage);
        isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        messages.add(ChatMessage(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          chatId: widget.chatId,
          content: 'Disculpe, he tenido un problema técnico temporal. '
                   'Si es una emergencia, llame al 123 inmediatamente.\n\n'
                   'Error: ${e.toString()}',
          role: MessageRole.assistant,
          timestamp: DateTime.now(),
        ));
      });

      _scrollToBottom();
    }
  }

  void _simulateAIResponse(String userMessage) {
    // This is a simulation - in real app this would call the AI service
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      String response;
      if (userMessage.toLowerCase().contains('dolor') &&
          userMessage.toLowerCase().contains('pecho')) {
        // Emergency response
        response = '⚠️ ALERTA MÉDICA ⚠️\n\n'
                  'El dolor de pecho puede indicar una emergencia médica.\n\n'
                  '🚨 RECOMENDACIÓN INMEDIATA:\n'
                  '• Llamar al 123 AHORA\n'
                  '• Acudir a urgencias inmediatamente\n'
                  '• No conducir por su cuenta\n\n'
                  'Mientras espera la ambulancia:\n'
                  '• Siéntese y manténgase calmado\n'
                  '• Afloje la ropa ajustada\n'
                  '• Si tiene nitroglicerina recetada, tómela';
      } else {
        // Regular triage questions
        response = 'Gracias por la información. Para evaluar mejor su situación, necesito hacerle algunas preguntas más:\n\n'
                  '¿Cuándo comenzaron estos síntomas? ¿Han empeorado con el tiempo?\n\n'
                  'Por favor, califique su dolor en una escala del 1 al 10, donde 10 es el peor dolor imaginable.';
      }

      final assistantMessage = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        chatId: widget.chatId,
        content: response,
        role: MessageRole.assistant,
        timestamp: DateTime.now(),
      );

      setState(() {
        messages.add(assistantMessage);
        isLoading = false;
      });

      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildVirtualDoctorOption() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.videocam, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                '¿NECESITA CONSULTA MÉDICA VIRTUAL?',
                style: GoogleFonts.openSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Si desea ser atendido por un médico real a través de videollamada, puede solicitar una consulta virtual especializada.',
            style: GoogleFonts.openSans(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showVirtualDoctorOptions(context),
              icon: const Icon(Icons.video_call, size: 18),
              label: const Text('Consultar con Médico Virtual'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVirtualDoctorOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'Consulta con Médico Virtual',
                style: GoogleFonts.openSans(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Conéctese con un médico certificado para una evaluación detallada',
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Features
              _buildFeatureItem(
                icon: Icons.video_call,
                title: 'Videollamada en HD',
                subtitle: 'Consulta cara a cara con especialistas',
              ),
              _buildFeatureItem(
                icon: Icons.access_time,
                title: 'Disponible 24/7',
                subtitle: 'Atención médica cuando la necesite',
              ),
              _buildFeatureItem(
                icon: Icons.medical_services,
                title: 'Médicos Certificados',
                subtitle: 'Profesionales registrados en Colombia',
              ),
              _buildFeatureItem(
                icon: Icons.receipt_long,
                title: 'Receta Digital',
                subtitle: 'Prescripciones válidas enviadas al correo',
              ),

              const SizedBox(height: 24),

              // Price
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    Text(
                      'Consulta Virtual Especializada',
                      style: GoogleFonts.openSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '\$50.000',
                          style: GoogleFonts.openSans(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        Text(
                          ' COP',
                          style: GoogleFonts.openSans(
                            fontSize: 16,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Pago seguro con PSE, tarjeta o Nequi',
                      style: GoogleFonts.openSans(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showPaymentDemo(context);
                      },
                      child: const Text('Agendar Consulta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.openSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.openSans(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPaymentDemo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.credit_card, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            const Text('Demo de Pago'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Esta es una demo del sistema de pago.',
              style: GoogleFonts.openSans(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    'Consulta Médica Virtual',
                    style: GoogleFonts.openSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$50.000 COP',
                    style: GoogleFonts.openSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'En la versión completa, aquí se integrarían métodos de pago como PSE, tarjetas de crédito, y billeteras digitales.',
                    style: GoogleFonts.openSans(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar Demo'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showPaymentSuccess(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simular Pago'),
          ),
        ],
      ),
    );
  }

  void _showPaymentSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            const Text('¡Pago Exitoso!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Su consulta ha sido agendada exitosamente.',
              style: GoogleFonts.openSans(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    'Cita Médica Virtual',
                    style: GoogleFonts.openSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fecha: Hoy, ${DateTime.now().hour + 1}:00',
                    style: GoogleFonts.openSans(fontSize: 12),
                  ),
                  Text(
                    'Dr. Especialista Virtual',
                    style: GoogleFonts.openSans(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recibirá un enlace de videollamada por correo en 5 minutos.',
                    style: GoogleFonts.openSans(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showChatInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.infoBlue),
            const SizedBox(width: 8),
            const Text('Información del Chat'),
          ],
        ),
        content: const Text(
          'Dr. PROMEVI es un asistente médico virtual que sigue el protocolo de triage colombiano para evaluar la urgencia de su condición médica.\n\n'
          'Esta evaluación es orientativa y no reemplaza la consulta médica profesional.\n\n'
          'En caso de emergencia, siempre llame al 123.',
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