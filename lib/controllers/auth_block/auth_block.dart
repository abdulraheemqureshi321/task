import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _auth;
  AuthBloc(this._auth) : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
  }


  Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _auth.login(e.email, e.password);
      emit(AuthAuthenticated());
    } catch (err) {
      emit(AuthError(_parse(err.toString())));
    }
  }

  Future<void> _onRegister(RegisterRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _auth.register(e.email, e.password);
      emit(AuthAuthenticated());
    } catch (err) {
      emit(AuthError(_parse(err.toString())));
    }
  }

  Future<void> _onLogout(LogoutRequested e, Emitter<AuthState> emit) async {
    await _auth.logout();
    emit(AuthUnauthenticated());
  }

  String _parse(String e) {
    if (e.contains('user-not-found'))    return 'No account found with this email.';
    if (e.contains('wrong-password'))    return 'Incorrect password.';
    if (e.contains('email-already-in-use')) return 'Email already registered.';
    if (e.contains('weak-password'))     return 'Password must be 6+ characters.';
    if (e.contains('invalid-email'))     return 'Enter a valid email address.';
    return 'Something went wrong. Try again.';
  }
}