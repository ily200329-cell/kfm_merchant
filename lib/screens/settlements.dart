import 'package:flutter/material.dart';
import '../core/api.dart';

class SettlementsScreen extends StatefulWidget {
  const SettlementsScreen({super.key});

  @override
  State<SettlementsScreen> createState() => _SettlementsScreenState();
}

class _SettlementsScreenState extends State<SettlementsScreen> {
  final List<dynamic> _list = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _load(replace: true);
  }

  Future<void> _load({bool replace = false}) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final p = replace ? 1 : _page;
      final data = await Api.getSettlements(page: p, status: _status);
      final items = (data['results'] ?? data) as List<dynamic>;
      setState(() {
        if (replace) _list
          ..clear()
          ..addAll(items);
        else
          _list.addAll(items);
        _hasMore = data['next'] != null;
        _page = replace ? 2 : _page + 1;
      });
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  String _fmt(dynamic v) {
    if (v == null) return '-';
    final n = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}원';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // 헤더
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('정산 내역',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _filterBtn('', '전체'),
                    const SizedBox(width: 8),
                    _filterBtn('WAIT', '입금대기'),
                    const SizedBox(width: 8),
                    _filterBtn('COMPLETE', '입금완료'),
                  ],
                ),
              ],
            ),
          ),

          // 리스트
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollEndNotification &&
                    n.metrics.extentAfter < 100 &&
                    _hasMore &&
                    !_loading) {
                  _load();
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () => _load(replace: true),
                color: const Color(0xFF1a56db),
                child: _list.isEmpty && !_loading
                    ? const Center(
                        child: Text('정산 내역이 없습니다.',
                            style: TextStyle(color: Color(0xFF9ca3af))))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        itemCount: _list.length + (_loading ? 1 : 0),
                        itemBuilder: (context, i) {
                          if (i == _list.length) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFF1a56db)),
                              ),
                            );
                          }
                          return _settleTile(_list[i]);
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterBtn(String val, String label) {
    final active = _status == val;
    return GestureDetector(
      onTap: () {
        setState(() => _status = val);
        _load(replace: true);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1a56db) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? const Color(0xFF1a56db)
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : const Color(0xFF374151),
          ),
        ),
      ),
    );
  }

  Widget _settleTile(dynamic s) {
    final status = s['status'] ?? 'WAIT';
    final isComplete = status == 'COMPLETE';
    final isHold = status == 'HOLD';

    Color statusColor;
    String statusLabel;
    Color statusBg;
    if (isComplete) {
      statusColor = const Color(0xFF059669);
      statusBg = const Color(0xFFecfdf5);
      statusLabel = '입금완료';
    } else if (isHold) {
      statusColor = const Color(0xFFd97706);
      statusBg = const Color(0xFFfffbeb);
      statusLabel = '입금보류';
    } else {
      statusColor = const Color(0xFF1a56db);
      statusBg = const Color(0xFFeff6ff);
      statusLabel = '입금대기';
    }

    final settleDate = (s['settle_date'] as String? ?? '').replaceFirst('T', ' ');
    final tradeDate = (s['trade_date'] as String? ?? '').replaceFirst('T', ' ');
    final pg = s['pg_provider'] ?? '';
    final pgLabel = {
      'KCP': 'KCP',
      'KOVAN': '코밴',
      'PAYSOLUTION': '페이솔루션',
      'NICEPAY': '나이스페이',
    }[pg] ?? pg;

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
                  '정산일: ${settleDate.length >= 10 ? settleDate.substring(0, 10) : settleDate}',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF6b7280)),
                ),
                if (tradeDate.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '거래일: ${tradeDate.length >= 10 ? tradeDate.substring(0, 10) : tradeDate}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9ca3af)),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  pgLabel,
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
                _fmt(s['net_amount'] ?? s['buy_amount']),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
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
