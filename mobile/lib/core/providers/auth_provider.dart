import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_model.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<UserModel?>((ref) {
  final auth = ref.watch(authServiceProvider);
  return auth.authStateChanges.map((user) {
    if (user == null) return null;
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Farmer',
      photoUrl: user.photoURL,
    );
  });
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  AuthService get _auth => _ref.read(authServiceProvider);

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _auth.signIn(email, password).then((_) {}),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    String? farmLocation,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _auth
          .register(
            email: email,
            password: password,
            displayName: displayName,
            farmLocation: farmLocation,
          )
          .then((_) {}),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

/// Demo login when Firebase is not configured.
final demoUserProvider = StateProvider<UserModel?>((ref) => null);
