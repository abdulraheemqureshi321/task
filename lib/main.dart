import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/controllers/auth_block/auth_block.dart';
import 'package:task/controllers/auth_block/auth_state.dart';
import 'package:task/controllers/news_block/news_block.dart';
import 'package:task/controllers/summary_block/summary_block.dart';
import 'package:task/firebase_options.dart';
import 'package:task/services/gemini_service.dart';
import 'package:task/services/news_services.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'utils/app_theme.dart';
import 'views/auth/login_screen.dart';
import 'views/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthService())),
        BlocProvider(create: (_) => NewsBloc(NewsService())),
        BlocProvider(create: (_) => SummaryBloc(GeminiService(), FirestoreService())),
      ],
      child: MaterialApp(
        title: 'News Summarizer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
        ),
        // Auto-route based on auth state
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (_, state) {
            if (state is AuthAuthenticated) return const HomeScreen();
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}