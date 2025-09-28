import 'triage_model.dart';

class ChatMessage {
  final String id;
  final String chatId;
  final String content;
  final MessageRole role;
  final DateTime timestamp;
  final bool isTriageResult;
  final TriageResult? triageData;
  final MessageStatus status;
  final List<String>? attachments;
  final Map<String, dynamic>? metadata;

  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.content,
    required this.role,
    required this.timestamp,
    this.isTriageResult = false,
    this.triageData,
    this.status = MessageStatus.sent,
    this.attachments,
    this.metadata,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      chatId: json['chatId'] as String,
      content: json['content'] as String,
      role: MessageRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => MessageRole.user,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isTriageResult: json['isTriageResult'] as bool? ?? false,
      triageData: json['triageData'] != null
          ? TriageResult.fromJson(json['triageData'])
          : null,
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'content': content,
      'role': role.name,
      'timestamp': timestamp.toIso8601String(),
      'isTriageResult': isTriageResult,
      'triageData': triageData?.toJson(),
      'status': status.name,
      'attachments': attachments,
      'metadata': metadata,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? chatId,
    String? content,
    MessageRole? role,
    DateTime? timestamp,
    bool? isTriageResult,
    TriageResult? triageData,
    MessageStatus? status,
    List<String>? attachments,
    Map<String, dynamic>? metadata,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      isTriageResult: isTriageResult ?? this.isTriageResult,
      triageData: triageData ?? this.triageData,
      status: status ?? this.status,
      attachments: attachments ?? this.attachments,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isFromUser => role == MessageRole.user;
  bool get isFromAssistant => role == MessageRole.assistant;
  bool get isSystemMessage => role == MessageRole.system;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ChatMessage(id: $id, role: $role, content: ${content.substring(0, content.length > 50 ? 50 : content.length)}...)';
  }
}

enum MessageRole {
  user,
  assistant,
  system,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}

extension MessageRoleExtension on MessageRole {
  String get displayName {
    switch (this) {
      case MessageRole.user:
        return 'Usuario';
      case MessageRole.assistant:
        return 'Dr. PROMEVI';
      case MessageRole.system:
        return 'Sistema';
    }
  }

  String get avatarAsset {
    switch (this) {
      case MessageRole.user:
        return 'assets/images/user_avatar.png';
      case MessageRole.assistant:
        return 'assets/images/doctor_avatar.png';
      case MessageRole.system:
        return 'assets/images/system_avatar.png';
    }
  }
}

class ChatSession {
  final String id;
  final String userId;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ChatSessionStatus status;
  final List<String> participantIds;
  final String? triageResultId;
  final Map<String, dynamic>? metadata;

  const ChatSession({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.participantIds,
    this.triageResultId,
    this.metadata,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      status: ChatSessionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ChatSessionStatus.active,
      ),
      participantIds: List<String>.from(json['participantIds'] ?? []),
      triageResultId: json['triageResultId'] as String?,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'status': status.name,
      'participantIds': participantIds,
      'triageResultId': triageResultId,
      'metadata': metadata,
    };
  }

  ChatSession copyWith({
    String? id,
    String? userId,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    ChatSessionStatus? status,
    List<String>? participantIds,
    String? triageResultId,
    Map<String, dynamic>? metadata,
  }) {
    return ChatSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      participantIds: participantIds ?? this.participantIds,
      triageResultId: triageResultId ?? this.triageResultId,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatSession && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ChatSession(id: $id, title: $title, status: $status)';
  }
}

enum ChatSessionStatus {
  active,
  completed,
  archived,
  emergency,
}

extension ChatSessionStatusExtension on ChatSessionStatus {
  String get displayName {
    switch (this) {
      case ChatSessionStatus.active:
        return 'Activa';
      case ChatSessionStatus.completed:
        return 'Completada';
      case ChatSessionStatus.archived:
        return 'Archivada';
      case ChatSessionStatus.emergency:
        return 'Emergencia';
    }
  }
}