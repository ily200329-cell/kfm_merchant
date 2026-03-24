import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/storage.dart';
import 'screens/login.dart';
import 'screens/dashboard.dart';
import 'screens/keyin.dart';
import 'screens/transactions.dart';
import 'screens/settlements.dart';
import 'screens/more.dart';

void main() {
  runApp(const MyApp());
}

// ─── 라우터 ─────────────────────────────────────────────
final _router = GoRouter(
  redirect: (context, state) async {
    final token = await Storage.getAccessToken();
    final loc = state.matchedLocation;
    final isLogin = loc == '/login';
    if (token == null && !isLogin) return '/login';
    if (token != null && isLogin) return '/main';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    // 수기결제·외부 화면은 쉘 바깥에서 push
    GoRoute(
      path: '/keyin',
      builder: (context, state) => const KeyinScreen(),
    ),
    GoRoute(
      path: '/paylink',
      builder: (context, state) => const _PlaceholderScreen(title: '링크결제'),
    ),
    GoRoute(
      path: '/vat',
      builder: (context, state) => const _PlaceholderScreen(title: '부가세 자료'),
    ),
    GoRoute(
      path: '/ministore',
      builder: (context, state) => const _PlaceholderScreen(title: '미니상점'),
    ),
    // 바텀탭 쉘
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/main',
            builder: (context, state) => const DashboardScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/settlements',
            builder: (context, state) => const SettlementsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
          ),
        ]),
      ],
    ),
  ],
  initialLocation: '/login',
);

// ─── 앱 ────────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '한국프리마켓',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1a56db)),
        useMaterial3: true,
        fontFamily: 'pretendard',
      ),
      routerConfig: _router,
    );
  }
}

// ─── 바텀 탭 쉘 ─────────────────────────────────────────
class _MainShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _MainShell({required this.navigationShell});

  static const _tabs = [
    _TabInfo(icon: Icons.home_outlined, activeIcon: Icons.home, label: '홈'),
    _TabInfo(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long, label: '거래'),
    _TabInfo(icon: Icons.account_balance_outlined, activeIcon: Icons.account_balance, label: '정산'),
    _TabInfo(icon: Icons.menu_outlined, activeIcon: Icons.menu, label: '더보기'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final tab = _tabs[i];
                final selected = navigationShell.currentIndex == i;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => navigationShell.goBranch(i,
                        initialLocation: i == navigationShell.currentIndex),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          selected ? tab.activeIcon : tab.icon,
                          size: 24,
                          color: selected
                              ? const Color(0xFF1a56db)
                              : const Color(0xFF9ca3af),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF1a56db)
                                : const Color(0xFF9ca3af),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabInfo {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _TabInfo(
      {required this.icon, required this.activeIcon, required this.label});
}

// ─── 임시 화면 (링크결제, 부가세, 미니상점) ────────────────
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              bottom: 16,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.arrow_back_ios_new,
                      size: 20, color: Color(0xFF374151)),
                ),
                const SizedBox(width: 12),
                Text(title,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827))),
              ],
            ),
          ),
          const Expanded(
            child: Center(
              child: Text('준비 중입니다.',
                  style:
                      TextStyle(fontSize: 15, color: Color(0xFF9ca3af))),
            ),
          ),
        ],
      ),
    );
  }
}
