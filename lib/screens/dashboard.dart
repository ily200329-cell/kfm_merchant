import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api.dart';
import '../core/storage.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final data = await Api.getStatCards();
      setState(() {
        _stats = data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await Storage.clearTokens();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a237e),
        title: const Text('가맹점 포털', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStats,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('매출 현황', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildStatCards(),
                    const SizedBox(height: 24),
                    const Text('메뉴', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildMenuGrid(),
                  ],
                ),
              ),
            ),
    );
  }

  String _formatAmount(dynamic value) {
    if (value == null) return '-';
    final n = int.tryParse(value.toString()) ?? 0;
    return '${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원';
  }

  Widget _buildStatCards() {
    // 다음 정산일 표시
    final nextDate = _stats?['next_settle_date'];
    final nextAmount = _stats?['next_settle_amount'];
    final nextLabel = nextDate != null ? '$nextDate\n${_formatAmount(nextAmount)}' : '-';

    final cards = [
      {'label': '어제 매출', 'key': 'yesterday', 'icon': Icons.trending_up, 'color': const Color(0xFF3949AB)},
      {'label': '오늘 매출', 'key': 'today', 'icon': Icons.today, 'color': const Color(0xFF00897B)},
      {'label': '당월 매출', 'key': 'month', 'icon': Icons.calendar_month, 'color': const Color(0xFFE53935)},
      {'label': '다음 정산일', 'key': '_next', 'icon': Icons.account_balance, 'color': const Color(0xFFF57C00)},
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: cards.map((card) {
        final key = card['key'] as String;
        final displayValue = key == '_next' ? nextLabel : _formatAmount(_stats?[key]);
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(card['icon'] as IconData, color: card['color'] as Color, size: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card['label'] as String, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                    displayValue,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: card['color'] as Color),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMenuGrid() {
    final menus = [
      {'label': '거래내역', 'icon': Icons.receipt_long, 'route': '/transactions'},
      {'label': '정산내역', 'icon': Icons.account_balance_wallet, 'route': '/settlements'},
      {'label': '수기결제', 'icon': Icons.credit_card, 'route': '/keyin'},
      {'label': '링크결제', 'icon': Icons.link, 'route': '/paylink'},
      {'label': '미니상점', 'icon': Icons.store, 'route': '/ministore'},
      {'label': '부가세자료', 'icon': Icons.description, 'route': '/vat'},
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: menus.map((menu) {
        return GestureDetector(
          onTap: () async {
            await context.push(menu['route'] as String);
            // 수기결제 등 완료 후 돌아오면 매출 자동 갱신
            if (mounted) _loadStats();
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(menu['icon'] as IconData, color: const Color(0xFF1a237e), size: 32),
                const SizedBox(height: 8),
                Text(menu['label'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
