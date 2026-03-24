import 'package:flutter/material.dart';
import '../core/api.dart';

const _pgLabels = {
  'KCP': 'KCP',
  'KOVAN': '코밴',
  'PAYSOLUTION': '페이솔루션',
  'NICEPAY': '나이스페이',
};

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final List<dynamic> _list = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = false;
  bool _refreshing = false;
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
      final data = await Api.getTransactions(page: p, status: _status);
      final items = (data['results'] ?? data) as List<dynamic>;
      setState(() {
        if (replace) _list
          ..clear()
          ..addAll(items);
        else
          _list.addAll(items);
        _hasMore = data['next'] != null;
        _page = replace ? 2 : _page + 1;
        _refreshing = false;
      });
    } catch (e) {
      setState(() => _refreshing = false);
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
                const Text('거래 내역',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _filterBtn('', '전체'),
                    const SizedBox(width: 8),
                    _filterBtn('PAID', '승인'),
                    const SizedBox(width: 8),
                    _filterBtn('CANCELLED', '취소'),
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
                onRefresh: () async {
                  setState(() => _refreshing = true);
                  await _load(replace: true);
                },
                color: const Color(0xFF1a56db),
                child: _list.isEmpty && !_loading
                    ? const Center(
                        child: Text('거래 내역이 없습니다.',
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
                          return _txTile(_list[i]);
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
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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

  Widget _txTile(dynamic tx) {
    final cancelled = tx['status'] == 'CANCELLED';
    final date = (tx['auth_date'] as String? ?? '').replaceFirst('T', ' ');
    final pg = _pgLabels[tx['pg_provider']] ?? tx['pg_provider'] ?? '';
    final card = tx['card_company'] ?? '';
    final inst = tx['installment'] ?? '00';
    final instLabel =
        (inst == '00' || inst == '0' || inst == '') ? '일시불' : '${int.tryParse(inst) ?? 0}개월';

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
                  [pg, if (card.isNotEmpty) card, instLabel]
                      .join(' · '),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151)),
                ),
                const SizedBox(height: 2),
                Text(
                  tx['auth_no'] ?? '',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF9ca3af)),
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
