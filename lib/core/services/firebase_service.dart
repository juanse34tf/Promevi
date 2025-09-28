import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/chat_message_model.dart';
import '../models/triage_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== AUTHENTICATION ====================

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  // ==================== USER MANAGEMENT ====================

  Future<void> saveUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .set(user.toJson(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) {
          if (doc.exists && doc.data() != null) {
            return UserModel.fromJson(doc.data()!);
          }
          return null;
        });
  }

  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({
            ...updates,
            'updatedAt': DateTime.now().toIso8601String(),
          });
    } catch (e) {
      rethrow;
    }
  }

  // ==================== TRIAGE MANAGEMENT ====================

  Future<void> saveTriageResult(TriageResult result) async {
    try {
      await _firestore
          .collection('triage_results')
          .doc(result.id)
          .set(result.toJson(), SetOptions(merge: true));

      // Also save to user's triage history
      await _firestore
          .collection('users')
          .doc(result.userId)
          .collection('triage_history')
          .doc(result.id)
          .set(result.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<TriageResult?> getTriageResult(String triageId) async {
    try {
      final doc = await _firestore.collection('triage_results').doc(triageId).get();
      if (doc.exists && doc.data() != null) {
        return TriageResult.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<TriageResult>> getUserTriageHistory(String userId, {int limit = 50}) async {
    try {
      final query = await _firestore
          .collection('users')
          .doc(userId)
          .collection('triage_history')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => TriageResult.fromJson(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<TriageResult>> getUserTriageHistoryStream(String userId, {int limit = 50}) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('triage_history')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((query) => query.docs
            .map((doc) => TriageResult.fromJson(doc.data()))
            .toList());
  }

  // ==================== CHAT MANAGEMENT ====================

  Future<void> createChatSession(ChatSession session) async {
    try {
      await _firestore
          .collection('chat_sessions')
          .doc(session.id)
          .set(session.toJson());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveChatMessage(ChatMessage message) async {
    try {
      await _firestore
          .collection('chat_sessions')
          .doc(message.chatId)
          .collection('messages')
          .doc(message.id)
          .set(message.toJson());

      // Update chat session's updatedAt timestamp
      await _firestore
          .collection('chat_sessions')
          .doc(message.chatId)
          .update({
            'updatedAt': DateTime.now().toIso8601String(),
          });
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<ChatMessage>> getChatMessages(String chatId) {
    return _firestore
        .collection('chat_sessions')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((query) => query.docs
            .map((doc) => ChatMessage.fromJson(doc.data()))
            .toList());
  }

  Future<List<ChatSession>> getUserChatSessions(String userId, {int limit = 50}) async {
    try {
      final query = await _firestore
          .collection('chat_sessions')
          .where('userId', isEqualTo: userId)
          .orderBy('updatedAt', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => ChatSession.fromJson(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<ChatSession>> getUserChatSessionsStream(String userId, {int limit = 50}) {
    return _firestore
        .collection('chat_sessions')
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((query) => query.docs
            .map((doc) => ChatSession.fromJson(doc.data()))
            .toList());
  }

  Future<void> updateChatSession(String chatId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection('chat_sessions')
          .doc(chatId)
          .update({
            ...updates,
            'updatedAt': DateTime.now().toIso8601String(),
          });
    } catch (e) {
      rethrow;
    }
  }

  // ==================== ANALYTICS & REPORTING ====================

  Future<void> logTriageEvent(String userId, Map<String, dynamic> eventData) async {
    try {
      await _firestore
          .collection('triage_events')
          .add({
            'userId': userId,
            'timestamp': FieldValue.serverTimestamp(),
            ...eventData,
          });
    } catch (e) {
      // Analytics errors should not break the app
      print('Analytics error: $e');
    }
  }

  Future<void> logChatEvent(String chatId, String userId, Map<String, dynamic> eventData) async {
    try {
      await _firestore
          .collection('chat_events')
          .add({
            'chatId': chatId,
            'userId': userId,
            'timestamp': FieldValue.serverTimestamp(),
            ...eventData,
          });
    } catch (e) {
      // Analytics errors should not break the app
      print('Analytics error: $e');
    }
  }

  // ==================== EMERGENCY PROTOCOLS ====================

  Future<void> triggerEmergencyAlert(String userId, TriageResult triageResult) async {
    try {
      await _firestore
          .collection('emergency_alerts')
          .add({
            'userId': userId,
            'triageResultId': triageResult.id,
            'urgencyLevel': triageResult.urgencyLevel,
            'condition': triageResult.condition,
            'redFlags': triageResult.redFlags,
            'timestamp': FieldValue.serverTimestamp(),
            'status': 'active',
            'location': null, // To be implemented with location services
          });

      // Log emergency event
      await logTriageEvent(userId, {
        'event': 'emergency_triggered',
        'urgencyLevel': triageResult.urgencyLevel,
        'condition': triageResult.condition,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ==================== OFFLINE SUPPORT ====================

  Future<void> enableOfflineSupport() async {
    try {
      await _firestore.enableNetwork();
      // Configure offline persistence
      await FirebaseFirestore.instance.enablePersistence();
    } catch (e) {
      print('Offline support error: $e');
    }
  }

  Future<void> disableOfflineSupport() async {
    try {
      await _firestore.disableNetwork();
    } catch (e) {
      print('Disable offline error: $e');
    }
  }
}