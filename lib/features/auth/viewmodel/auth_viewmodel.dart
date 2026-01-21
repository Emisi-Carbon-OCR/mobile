import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;
  AuthState({this.isLoading = false, this.error, this.isSuccess = false});
}

class AuthViewModel extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  AuthViewModel(this._repository) : super(AuthState());

  // Login Biasa
  Future<void> login(String email, String password) async {
    state = AuthState(isLoading: true);
    try {
      await _repository.login(email, password);
      state = AuthState(isSuccess: true, isLoading: false);
    } catch (e) {
      state = AuthState(error: e.toString(), isLoading: false);
    }
  }

  // Register Biasa
  Future<void> register(String email, String password, String name) async {
    state = AuthState(isLoading: true);
    try {
      await _repository.register(email, password, name);
      state = AuthState(isSuccess: true, isLoading: false);
    } catch (e) {
      state = AuthState(error: e.toString(), isLoading: false);
    }
  }

  // Login Google Native (Baru)
  Future<void> loginWithGoogle() async {
    state = AuthState(isLoading: true);
    try {
      await _repository.loginWithGoogleNative();
      state = AuthState(isSuccess: true, isLoading: false);
    } catch (e) {
      state = AuthState(error: e.toString(), isLoading: false);
    }
  }
}

final authRepositoryProvider = Provider((ref) => AuthRepository());
final authViewModelProvider = StateNotifierProvider<AuthViewModel, AuthState>((ref) {
  return AuthViewModel(ref.read(authRepositoryProvider));
});