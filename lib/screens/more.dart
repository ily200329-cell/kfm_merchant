import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api.dart';
import '../core/storage.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await Api.getStatCards();
      if (mounted) setState(() => _stats = data);
    } catch (_) {}
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('로그아웃',
                  style: TextStyle(color: Color(0xFFf43f5e)))),
        ],
      ),
    );
    if (ok == true) {
      await Storage.clearTokens();
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final name =
        _stats?['merchant_name'] ?? _stats?['display_name'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: CustomScrollView(
        slivers: [
          // 헤더
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                left: 20,
                right: 20,
                bottom: 16,
              ),
              child: const Text('더보기',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827))),
            ),
          ),

          // 가맹점 프로필 카드
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              decoration: BoxDecoration(
                color: const Color(0xFF1a56db),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.storefront,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isNotEmpty ? name : '가맹점',
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        if (_stats?['fee_rate'] != null)
                          Text(
                            '수수료 ${_stats!['fee_rate']}%',
                            style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.8)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 메뉴 섹션
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Column(
                children: [
                  _section('결제', [
                    _menuItem(Icons.credit_card, '수기결제', '카드번호 직접 입력 결제',
                        const Color(0xFF1a56db), () => context.push('/keyin')),
                    _menuItem(Icons.link, '링크결제', '결제 링크 생성 및 공유',
                        const Color(0xFF0891b2), () => context.push('/paylink')),
                  ]),
                  const SizedBox(height: 10),
                  _section('조회', [
                    _menuItem(Icons.receipt_long, '거래 내역', '승인·취소 거래 조회',
                        const Color(0xFF059669), () => context.go('/transactions')),
                    _menuItem(Icons.account_balance, '정산 내역', 'D+5 정산 현황',
                        const Color(0xFF7c3aed), () => context.go('/settlements')),
                    _menuItem(Icons.description, '부가세 자료', '연간 매출 세금 자료',
                        const Color(0xFF0f766e), () => context.push('/vat')),
                  ]),
                  const SizedBox(height: 10),
                  _section('상점', [
                    _menuItem(Icons.storefront, '미니상점', '온라인 쇼핑몰 관리',
                        const Color(0xFF7c3aed), () => context.push('/ministore')),
                  ]),
                  const SizedBox(height: 10),
                  _section('계정', [
                    _menuItem(Icons.logout, '로그아웃', '',
                        const Color(0xFFf43f5e), _logout),
                  ]),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF9ca3af),
                    letterSpacing: 0.5)),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, String sub, Color color,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111827))),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(sub,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9ca3af))),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: Color(0xFFd1d5db), size: 20),
          ],
        ),
      ),
    );
  }
}
