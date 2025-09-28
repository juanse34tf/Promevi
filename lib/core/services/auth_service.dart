import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseService _firebaseService = FirebaseService();

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;
  bool get isSignedIn => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== EMAIL/PASSWORD AUTHENTICATION ====================

  Future<AuthResult> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        final userModel = await _firebaseService.getUser(credential.user!.uid);
        return AuthResult.success(
          user: credential.user!,
          userModel: userModel,
          isNewUser: false,
        );
      }

      return AuthResult.failure('Error de autenticación');
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e.code));
    } catch (e) {
      return AuthResult.failure('Error inesperado: ${e.toString()}');
    }
  }

  Future<AuthResult> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required int age,
    required String gender,
    required String eps,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        // Update display name
        await credential.user!.updateDisplayName(name);

        // Create user model
        final userModel = UserModel(
          id: credential.user!.uid,
          email: email.trim(),
          name: name,
          photoUrl: credential.user!.photoURL,
          age: age,
          gender: gender,
          eps: eps,
          medicalHistory: [],
          allergies: [],
          medications: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Save to Firestore
        await _firebaseService.saveUser(userModel);

        return AuthResult.success(
          user: credential.user!,
          userModel: userModel,
          isNewUser: true,
        );
      }

      return AuthResult.failure('Error al crear cuenta');
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e.code));
    } catch (e) {
      return AuthResult.failure('Error inesperado: ${e.toString()}');
    }
  }

  // ==================== GOOGLE SIGN IN ====================

  Future<AuthResult> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return AuthResult.failure('Inicio de sesión cancelado');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final existingUser = await _firebaseService.getUser(userCredential.user!.uid);

        if (existingUser == null) {
          // New user - need to complete profile
          final userModel = UserModel(
            id: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            name: userCredential.user!.displayName ?? '',
            photoUrl: userCredential.user!.photoURL,
            age: 0, // Will be updated in profile completion
            gender: '', // Will be updated in profile completion
            eps: '', // Will be updated in profile completion
            medicalHistory: [],
            allergies: [],
            medications: [],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await _firebaseService.saveUser(userModel);

          return AuthResult.success(
            user: userCredential.user!,
            userModel: userModel,
            isNewUser: true,
          );
        } else {
          return AuthResult.success(
            user: userCredential.user!,
            userModel: existingUser,
            isNewUser: false,
          );
        }
      }

      return AuthResult.failure('Error de autenticación con Google');
    } catch (e) {
      return AuthResult.failure('Error con Google Sign In: ${e.toString()}');
    }
  }

  // ==================== PASSWORD RESET ====================

  Future<AuthResult> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return AuthResult.success(message: 'Email de recuperación enviado');
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e.code));
    } catch (e) {
      return AuthResult.failure('Error inesperado: ${e.toString()}');
    }
  }

  // ==================== PROFILE UPDATE ====================

  Future<AuthResult> updateProfile({
    String? name,
    String? photoUrl,
    int? age,
    String? gender,
    String? eps,
    List<String>? medicalHistory,
    List<String>? allergies,
    List<String>? medications,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.failure('Usuario no autenticado');
      }

      // Update Firebase Auth profile
      if (name != null || photoUrl != null) {
        await user.updateDisplayName(name);
        if (photoUrl != null) {
          await user.updatePhotoURL(photoUrl);
        }
      }

      // Update Firestore user document
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;
      if (age != null) updates['age'] = age;
      if (gender != null) updates['gender'] = gender;
      if (eps != null) updates['eps'] = eps;
      if (medicalHistory != null) updates['medicalHistory'] = medicalHistory;
      if (allergies != null) updates['allergies'] = allergies;
      if (medications != null) updates['medications'] = medications;

      if (updates.isNotEmpty) {
        await _firebaseService.updateUser(user.uid, updates);
      }

      return AuthResult.success(message: 'Perfil actualizado correctamente');
    } catch (e) {
      return AuthResult.failure('Error al actualizar perfil: ${e.toString()}');
    }
  }

  // ==================== EMAIL VERIFICATION ====================

  Future<AuthResult> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.failure('Usuario no autenticado');
      }

      if (user.emailVerified) {
        return AuthResult.success(message: 'Email ya verificado');
      }

      await user.sendEmailVerification();
      return AuthResult.success(message: 'Email de verificación enviado');
    } catch (e) {
      return AuthResult.failure('Error al enviar verificación: ${e.toString()}');
    }
  }

  Future<void> checkEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.reload();
    }
  }

  // ==================== SIGN OUT ====================

  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      print('Error durante sign out: $e');
      // Forzar sign out incluso si hay errores
      await _auth.signOut();
    }
  }

  // ==================== USER MANAGEMENT ====================

  Future<UserModel?> getCurrentUserModel() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    return await _firebaseService.getUser(user.uid);
  }

  Stream<UserModel?> getCurrentUserModelStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firebaseService.getUserStream(user.uid);
  }

  // ==================== ACCOUNT DELETION ====================

  Future<AuthResult> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.failure('Usuario no autenticado');
      }

      // TODO: Implement user data deletion from Firestore
      // This should include all user documents, chat history, triage results, etc.

      await user.delete();
      return AuthResult.success(message: 'Cuenta eliminada correctamente');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return AuthResult.failure('Necesita iniciar sesión nuevamente para eliminar la cuenta');
      }
      return AuthResult.failure(_getAuthErrorMessage(e.code));
    } catch (e) {
      return AuthResult.failure('Error al eliminar cuenta: ${e.toString()}');
    }
  }

  // ==================== HELPER METHODS ====================

  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No existe una cuenta con este email';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este email';
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'invalid-email':
        return 'Email inválido';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada';
      case 'too-many-requests':
        return 'Demasiados intentos. Intente más tarde';
      case 'operation-not-allowed':
        return 'Operación no permitida';
      case 'requires-recent-login':
        return 'Necesita iniciar sesión nuevamente';
      default:
        return 'Error de autenticación: $errorCode';
    }
  }

  // ==================== VALIDATION HELPERS ====================

  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static bool isValidPassword(String password) {
    // At least 8 characters, 1 uppercase, 1 lowercase, 1 number
    return password.length >= 8 &&
           RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password);
  }

  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email es requerido';
    }
    if (!isValidEmail(email)) {
      return 'Email inválido';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Contraseña es requerida';
    }
    if (!isValidPassword(password)) {
      return 'La contraseña debe tener al menos 8 caracteres, una mayúscula, una minúscula y un número';
    }
    return null;
  }

  static String? validateName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Nombre es requerido';
    }
    if (name.length < 2) {
      return 'Nombre debe tener al menos 2 caracteres';
    }
    return null;
  }
}

// ==================== AUTH RESULT CLASS ====================

class AuthResult {
  final bool isSuccess;
  final String? message;
  final User? user;
  final UserModel? userModel;
  final bool isNewUser;

  AuthResult._({
    required this.isSuccess,
    this.message,
    this.user,
    this.userModel,
    this.isNewUser = false,
  });

  factory AuthResult.success({
    String? message,
    User? user,
    UserModel? userModel,
    bool isNewUser = false,
  }) {
    return AuthResult._(
      isSuccess: true,
      message: message,
      user: user,
      userModel: userModel,
      isNewUser: isNewUser,
    );
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(
      isSuccess: false,
      message: message,
    );
  }
}