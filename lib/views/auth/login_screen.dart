import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/controllers/auth_block/auth_block.dart';
import 'package:task/controllers/auth_block/auth_event.dart';
import 'package:task/controllers/auth_block/auth_state.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive.dart';
import '../home/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool  _obscure      = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final pass  = _passwordCtrl.text.trim();
    if (email.isEmpty || pass.isEmpty) return;
    context.read<AuthBloc>().add(LoginRequested(email, pass));
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthAuthenticated) {
          Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (_) => const HomeScreen()));
        }
        if (state is AuthError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: r.hPad, vertical: r.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: r.formMaxW),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDim,
                        borderRadius: BorderRadius.circular(r.radius),
                      ),
                      child: const Icon(Icons.newspaper_rounded, color: AppColors.primary, size: 30),
                    ),
                    SizedBox(height: r.md),

                    Text('Welcome Back',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(26, tablet: 30, desktop: 34), fontWeight: FontWeight.bold)),
                    SizedBox(height: r.xs),
                    Text('Sign in to continue',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(14, tablet: 15, desktop: 16))),
                    SizedBox(height: r.xl),

                    _Field(ctrl: _emailCtrl, label: 'Email', icon: Icons.email_outlined, obscure: false),
                    SizedBox(height: r.sm),
                    _Field(
                      ctrl: _passwordCtrl, label: 'Password',
                      icon: Icons.lock_outline, obscure: _obscure,
                      toggleObscure: () => setState(() => _obscure = !_obscure),
                    ),
                    SizedBox(height: r.lg),

                    // Login button
                    BlocBuilder<AuthBloc, AuthState>(builder: (ctx, state) {
                      return SizedBox(
                        width: double.infinity, height: r.buttonH,
                        child: ElevatedButton(
                          onPressed: state is AuthLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radius)),
                            elevation: 0,
                          ),
                          child: state is AuthLoading
                              ? const SizedBox(width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : Text('Login',
                                  style: TextStyle(fontSize: r.fs(15, tablet: 16), fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      );
                    }),
                    SizedBox(height: r.md),

                    // Register link
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        child: RichText(
                          text: TextSpan(
                            text: "Don't have an account?  ",
                            style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(13, tablet: 14)),
                            children: [
                              TextSpan(text: 'Register',
                                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: r.fs(13, tablet: 14))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared text field widget ──────────────────
class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String    label;
  final IconData  icon;
  final bool      obscure;
  final VoidCallback? toggleObscure;

  const _Field({
    required this.ctrl, required this.label,
    required this.icon, required this.obscure,
    this.toggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(14, tablet: 15)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(13, tablet: 14)),
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        suffixIcon: toggleObscure != null
          ? IconButton(
              icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textSecondary, size: 20),
              onPressed: toggleObscure)
          : null,
        filled: true,
        fillColor: AppColors.card,
        contentPadding: EdgeInsets.symmetric(horizontal: r.md, vertical: r.sm),
        border:        OutlineInputBorder(borderRadius: BorderRadius.circular(r.radius), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r.radius), borderSide: const BorderSide(color: AppColors.border, width: 0.8)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(r.radius), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}