import 'dart:async';

// Mock Authentication Result
class AuthResult {
  final AuthUser? user;
  final String? errorCode;
  final String? errorMessage;

  const AuthResult({
    this.user,
    this.errorCode,
    this.errorMessage,
  });

  bool get isSuccess => user != null && errorCode == null;
}

// Mock User class for authentication
class AuthUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;

  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
  });
}

// Authentication Service Interface
abstract class AuthenticationService {
  // Email/Password authentication
  Future<AuthResult> signInWithEmailAndPassword(String email, String password);
  Future<AuthResult> createUserWithEmailAndPassword(String email, String password);
  
  // Social authentication
  Future<AuthResult> signInWithGoogle();
  
  // User management
  Future<void> signOut();
  Future<void> updateUserProfile({String? displayName, String? photoUrl});
  Future<void> sendPasswordResetEmail(String email);
  
  // User state
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;
}

// Mock implementation for development
class MockAuthenticationService implements AuthenticationService {
  AuthUser? _currentUser;
  final StreamController<AuthUser?> _authStateController = 
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _authStateController.stream;

  @override
  Future<AuthResult> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation
    if (email.isEmpty || password.isEmpty) {
      return const AuthResult(
        errorCode: 'invalid-credentials',
        errorMessage: 'Invalid email or password',
      );
    }
    
    // Create mock user
    final user = AuthUser(
      uid: 'mock_${email.hashCode}',
      email: email,
      displayName: email.split('@').first,
    );
    
    _currentUser = user;
    _authStateController.add(user);
    
    return AuthResult(user: user);
  }

  @override
  Future<AuthResult> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock validation
    if (email.isEmpty || password.length < 6) {
      return const AuthResult(
        errorCode: 'weak-password',
        errorMessage: 'Password should be at least 6 characters',
      );
    }
    
    // Create mock user
    final user = AuthUser(
      uid: 'new_mock_${email.hashCode}',
      email: email,
      displayName: email.split('@').first,
    );
    
    _currentUser = user;
    _authStateController.add(user);
    
    return AuthResult(user: user);
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Create mock Google user
    final user = AuthUser(
      uid: 'google_mock_${DateTime.now().millisecondsSinceEpoch}',
      email: 'user@gmail.com',
      displayName: 'Google User',
      photoURL: 'https://via.placeholder.com/150',
    );
    
    _currentUser = user;
    _authStateController.add(user);
    
    return AuthResult(user: user);
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  Future<void> updateUserProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (_currentUser != null) {
      final updatedUser = AuthUser(
        uid: _currentUser!.uid,
        email: _currentUser!.email,
        displayName: displayName ?? _currentUser!.displayName,
        photoURL: photoUrl ?? _currentUser!.photoURL,
      );
      
      _currentUser = updatedUser;
      _authStateController.add(updatedUser);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock password reset - in real implementation, this would send an email
  }

  void dispose() {
    _authStateController.close();
  }
}

// Connectivity Service
abstract class ConnectivityService {
  Future<bool> isConnected();
  Stream<bool> get connectivityStream;
}

class MockConnectivityService implements ConnectivityService {
  final StreamController<bool> _connectivityController = 
      StreamController<bool>.broadcast();

  @override
  Future<bool> isConnected() async {
    // Mock: assume always connected
    return true;
  }

  @override
  Stream<bool> get connectivityStream => _connectivityController.stream;

  void dispose() {
    _connectivityController.close();
  }
}