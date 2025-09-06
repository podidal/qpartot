import 'dart:async';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/models.dart';
import '../../../shared/repositories/repositories.dart';
import '../../../core/services/services.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final UserRepository _userRepository;
  final AuthenticationService _authService;
  final uuid = const Uuid();

  AuthBloc({
    required UserRepository userRepository,
    required AuthenticationService authService,
  })  : _userRepository = userRepository,
        _authService = authService,
        super(const AuthInitial()) {
    on<AuthInitialize>(_onAuthInitialize);
    on<LoginRequested>(_onLoginRequested);
    on<GoogleLoginRequested>(_onGoogleLoginRequested);
    on<GuestModeRequested>(_onGuestModeRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<UserProfileUpdateRequested>(_onUserProfileUpdateRequested);
  }

  Future<void> _onAuthInitialize(
    AuthInitialize event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      
      // Check if it's the first launch
      final isFirstLaunch = await _userRepository.isFirstLaunch();
      if (isFirstLaunch) {
        emit(const AuthFirstLaunch());
        return;
      }
      
      // Check for existing user
      final currentUser = await _userRepository.getCurrentUser();
      if (currentUser != null) {
        // Update last active time
        await _userRepository.updateLastActiveTime();
        emit(AuthAuthenticated(user: currentUser));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(message: 'Failed to initialize authentication: $e'));
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      
      final authResult = await _authService.signInWithEmailAndPassword(
        event.email,
        event.password,
      );
      
      if (authResult.user != null) {
        final user = User(
          id: authResult.user!.uid,
          email: authResult.user!.email,
          displayName: authResult.user!.displayName,
          photoUrl: authResult.user!.photoURL,
          isGuest: false,
          createdAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
        );
        
        await _userRepository.saveUser(user);
        await _userRepository.markFirstLaunchComplete();
        
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthError(message: 'Login failed: No user returned'));
      }
    } catch (e) {
      emit(AuthError(message: 'Login failed: $e'));
    }
  }

  Future<void> _onGoogleLoginRequested(
    GoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      
      final authResult = await _authService.signInWithGoogle();
      
      if (authResult.user != null) {
        final user = User(
          id: authResult.user!.uid,
          email: authResult.user!.email,
          displayName: authResult.user!.displayName,
          photoUrl: authResult.user!.photoURL,
          isGuest: false,
          createdAt: DateTime.now(),
          lastActiveAt: DateTime.now(),
        );
        
        await _userRepository.saveUser(user);
        await _userRepository.markFirstLaunchComplete();
        
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthError(message: 'Google login failed: No user returned'));
      }
    } catch (e) {
      emit(AuthError(message: 'Google login failed: $e'));
    }
  }

  Future<void> _onGuestModeRequested(
    GuestModeRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      
      final guestUser = User(
        id: 'guest_${uuid.v4()}',
        isGuest: true,
        displayName: 'Guest User',
        createdAt: DateTime.now(),
        lastActiveAt: DateTime.now(),
      );
      
      await _userRepository.saveUser(guestUser);
      await _userRepository.markFirstLaunchComplete();
      
      emit(AuthAuthenticated(user: guestUser));
    } catch (e) {
      emit(AuthError(message: 'Failed to create guest user: $e'));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());
      
      final currentUser = await _userRepository.getCurrentUser();
      
      // Sign out from Firebase if not guest user
      if (currentUser != null && !currentUser.isGuest) {
        await _authService.signOut();
      }
      
      // Clear local user data
      await _userRepository.clearUser();
      
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(message: 'Logout failed: $e'));
    }
  }

  Future<void> _onUserProfileUpdateRequested(
    UserProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final currentUser = await _userRepository.getCurrentUser();
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(
          displayName: event.displayName,
          photoUrl: event.photoUrl,
          lastActiveAt: DateTime.now(),
        );
        
        await _userRepository.saveUser(updatedUser);
        
        // Update Firebase profile if not guest
        if (!currentUser.isGuest) {
          await _authService.updateUserProfile(
            displayName: event.displayName,
            photoUrl: event.photoUrl,
          );
        }
        
        emit(AuthAuthenticated(user: updatedUser));
      }
    } catch (e) {
      emit(AuthError(message: 'Failed to update profile: $e'));
    }
  }
}