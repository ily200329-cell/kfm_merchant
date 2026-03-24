import 'package:flutter/material.dart';
import '../core/api.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<dynamic> _items = [];
  bool _loading = true;
  int _page = 1;
  bool _hasMore = true;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          !_loading && _hasMore) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      setState(() { _items = []; _page = 1; _hasMore = true; });
    }
    setState(() => _loading = true);
    try {
      final data = await Api.getTransactions(page: _page);
      final results = data['results'] as List? ?? [];
      setState(() {
        _items.addAll(results);
        _hasMore = data['next'] != null;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    _page++;
    await _load();
  }

  String _formatAmount(dynamic v) {
    if (v == null) return '-';
    final n = int.tryParse(v.toString()) ?? 0;
    return '${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원';
  }

  String _formatDate(String? iso) {
    if (iso == null) return '-';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.month.toString().padLeft(2, '0')}.${dt.day.toString().padLeft(2, '0')} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso.substring(0, 10);
    }
  }

  Color _pgColor(String? pg) {
    switch (pg) {
      case 'KCP':        return const Color(0xFF0891b2);
      case 'KOVAN':      return const Color(0xFF6366f1);
      case 'PAYSOLUTION': return const Color(0xFF059669);
      case 'NICEPAY':    return const Color(0xFFf59e0b);
      default:           return Colors.grey;
    }
  }

  String _pgLabel(String? pg) {
    switch (pg) {
      case 'KCP':        return 'KCP';
      case 'KOVAN':      return '코밴';
      case 'PAYSOLUTION': return '페이솔루션';
      case 'NICEPAY':    return '나이스페이';
      default:           return pg ?? '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a237e),
        title: const Text('거래내역', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(reset: true),
        child: _loading && _items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const Center(child: Text('거래내역이 없습니다.', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: _items.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _items.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final tx = _items[i];
                      final isCancelled = (tx['status'] ?? '').toString().contains('CANCEL');
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                        ),
                        child: Row(
                          children: [
                            // PG 뱃지
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _pgColor(tx['pg_provider']).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _pgLabel(tx['pg_provider']),
                                style: TextStyle(fontSize: 11, color: _pgColor(tx['pg_provider']), fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // 날짜 + 승인번호
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _formatDate(tx['auth_date']),
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    tx['auth_no'] ?? '-',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            // 금액 + 상태
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  isCancelled
                                      ? '-${_formatAmount(tx['amount'])}'
                                      : _formatAmount(tx['amount']),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: isCancelled ? const Color(0xFFf43f5e) : const Color(0xFF1a237e),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isCancelled
                                        ? const Color(0xFFfee2e2)
                                        : const Color(0xFFdcfce7),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isCancelled ? '취소' : '승인',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isCancelled ? const Color(0xFFdc2626) : const Color(0xFF16a34a),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
