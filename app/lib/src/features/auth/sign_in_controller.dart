import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';
import 'data/auth_repository.dart';

class SignInState {
  const SignInState({this.busy = false, this.failure});

  final bool busy;
  final AuthFailure? failure;
}

class SignInController extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInState();

  /// Signs in and creates/updates the user's profile document.
  Future<void> signInWithGoogle({required String languageCode}) async {
    if (state.busy) return;
    state = const SignInState(busy: true);
    final auth = ref.read(authRepositoryProvider);
    try {
      final user = await auth.signInWithGoogle();
      try {
        await ref
            .read(userProfileRepositoryProvider)
            .ensureProfile(user, languageCode: languageCode);
      } catch (e) {
        // Don't leave a half-registered account signed in.
        await auth.signOut();
        rethrow;
      }
      state = const SignInState();
    } on AuthFailure catch (f) {
      state = SignInState(
        failure: f.reason == AuthFailureReason.cancelled ? null : f,
      );
    } catch (e) {
      state = SignInState(
        failure: AuthFailure(AuthFailureReason.unknown, e.toString()),
      );
    }
  }
}

final signInControllerProvider =
    NotifierProvider<SignInController, SignInState>(SignInController.new);
