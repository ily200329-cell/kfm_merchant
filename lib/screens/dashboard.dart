import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/api.dart';
import '../core/storage.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _txList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        Api.getStatCards(),
        Api.getTransactions(page: 1),
      ]);
      setState(() {
        _stats = results[0];
        final txData = results[1];
        _txList = (txData['results'] ?? txData) as List<dynamic>;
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

  String _fmt(dynamic v) {
    if (v == null) return '-';
    final n = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원';
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a56db)))
          : RefreshIndicator(
              onRefresh: _load,
              color: const Color(0xFF1a56db),
              child: CustomScrollView(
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('안녕하세요 👋',
                                  style: TextStyle(
                                      fontSize: 13, color: Color(0xFF6b7280))),
                              const SizedBox(height: 2),
                              Text(
                                stats?['merchant_name'] ?? stats?['display_name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout,
                                color: Color(0xFF6b7280)),
                            onPressed: _logout,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 스탯 카드 2x2
                  if (stats != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                      sliver: SliverGrid(
                        delegate: SliverChildListDelegate([
                          StatCard(
                            label: '어제 매출',
                            value: _fmt(stats['yesterday']),
                            color: const Color(0xFF1a56db),
                          ),
                          StatCard(
                            label: '오늘 매출',
                            value: _fmt(stats['today']),
                            sub: stats['fee_rate'] != null
                                ? '수수료 ${stats['fee_rate']}%'
                                : null,
                            color: const Color(0xFF059669),
                          ),
                          StatCard(
                            label: '당월 매출',
                            value: _fmt(stats['month']),
                            color: const Color(0xFF7c3aed),
                          ),
                          StatCard(
                            label: '다음 정산',
                            value: _fmt(stats['next_settle_amount']),
                            sub: stats['next_settle_date'],
                            color: const Color(0xFFdc2626),
                          ),
                        ]),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.7,
                        ),
                      ),
                    ),

                  // 빠른 메뉴
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('빠른 메뉴',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF374151))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _quickBtn(Icons.credit_card, '수기결제',
                                  const Color(0xFF1a56db), '/keyin'),
                              const SizedBox(width: 10),
                              _quickBtn(Icons.link, '링크결제',
                                  const Color(0xFF0891b2), '/paylink'),
                              const SizedBox(width: 10),
                              _quickBtn(Icons.description, '부가세자료',
                                  const Color(0xFF0f766e), '/vat'),
                              const SizedBox(width: 10),
                              _quickBtn(Icons.storefront, '미니상점',
                                  const Color(0xFF7c3aed), '/ministore'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 최근 거래
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                      child: const Text('최근 거래',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151))),
                    ),
                  ),

                  if (_txList.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text('거래 내역이 없습니다.',
                              style: TextStyle(color: Color(0xFF9ca3af))),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding:
                          const EdgeInsets.fromLTRB(14, 0, 14, 80),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => _txTile(_txList[i]),
                          childCount: _txList.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _quickBtn(
      IconData icon, String label, Color color, String route) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.push(route),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _txTile(dynamic tx) {
    final cancelled = tx['status'] == 'CANCELLED';
    final date = (tx['auth_date'] as String? ?? '').replaceFirst('T', ' ');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1))
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date.length >= 16 ? date.substring(0, 16) : date,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF6b7280)),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx['card_company'] ?? '-'} · ${tx['auth_no'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151)),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${cancelled ? '-' : ''}${_fmt(tx['amount'])}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cancelled
                      ? const Color(0xFFf43f5e)
                      : const Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cancelled
                      ? const Color(0xFFfff1f2)
                      : const Color(0xFFecfdf5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  cancelled ? '취소' : '승인',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cancelled
                        ? const Color(0xFFf43f5e)
                        : const Color(0xFF059669),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
