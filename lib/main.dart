import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/storage.dart';
import 'screens/login.dart';
import 'screens/dashboard.dart';
import 'screens/keyin.dart';
import 'screens/transactions.dart';

void main() {
  runApp(const MyApp());
}

final _router = GoRouter(
  redirect: (context, state) async {
    final token = await Storage.getAccessToken();
    final isLogin = state.matchedLocation == '/login';
    if (token == null && !isLogin) return '/login';
    if (token != null && isLogin) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/keyin', builder: (context, state) => const KeyinScreen()),
    GoRoute(path: '/transactions', builder: (context, state) => const TransactionsScreen()),
  ],
  initialLocation: '/login',
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '한국프리마켓',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1a237e)),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
