// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:coba_1/features/auth/splash_screen.dart';
import 'package:coba_1/core/theme_provider.dart';
import 'package:coba_1/core/providers/auth_provider.dart';
import 'package:coba_1/core/providers/job_provider.dart';
import 'package:coba_1/core/app_theme.dart';
import 'package:coba_1/features/auth/login_page.dart';
import 'package:coba_1/features/auth/register_page.dart';
import 'package:coba_1/features/home/home_page.dart';
import 'package:coba_1/features/jobs/job_list.dart';
import 'package:coba_1/features/jobs/job_detail.dart';
import 'package:coba_1/features/jobs/review_form.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Gawee App',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: AppTheme.lightTheme(
            themeProvider.primaryColor,
            themeProvider.lightScaffoldColor,
          ),
          darkTheme: AppTheme.darkTheme(themeProvider.primaryColor),
          home: const SplashScreen(),
          routes: {
            '/login': (ctx) => const LoginPage(),
            '/register': (ctx) => const RegisterPage(),
            '/home': (ctx) => const HomePage(),
            '/jobs': (ctx) => const JobListPage(),
            '/jobs/new': (ctx) => const ReviewFormPage(jobId: 0),
          },
          onGenerateRoute: (settings) {
            final name = settings.name ?? '';
            final uri = Uri.parse(name);
            final segments = uri.pathSegments;
            if (segments.isNotEmpty && segments[0] == 'jobs') {
              if (segments.length == 2) {
                final id = int.tryParse(segments[1]);
                if (id != null) {
                  return MaterialPageRoute(
                    builder: (_) => JobDetailPage(id: id),
                  );
                }
              }
            }
            return null;
          },
        );
      },
    );
  }
}
