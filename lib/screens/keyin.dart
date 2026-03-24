import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import '../core/api.dart';

class KeyinScreen extends StatefulWidget {
  const KeyinScreen({super.key});

  @override
  State<KeyinScreen> createState() => _KeyinScreenState();
}

class _KeyinScreenState extends State<KeyinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _cardNoCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _birthCtrl = TextEditingController();
  String _installment = '00';
  bool _loading = false;

  final List<Map<String, String>> _installments = [
    {'value': '00', 'label': '일시불'},
    {'value': '02', 'label': '2개월'},
    {'value': '03', 'label': '3개월'},
    {'value': '04', 'label': '4개월'},
    {'value': '05', 'label': '5개월'},
    {'value': '06', 'label': '6개월'},
    {'value': '07', 'label': '7개월'},
    {'value': '08', 'label': '8개월'},
    {'value': '09', 'label': '9개월'},
    {'value': '10', 'label': '10개월'},
    {'value': '11', 'label': '11개월'},
    {'value': '12', 'label': '12개월'},
  ];

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await Api.keyinPay(
        amount: int.parse(_amountCtrl.text.replaceAll(',', '')),
        cardNo: _cardNoCtrl.text.replaceAll(' ', ''),
        expiry: _expiryCtrl.text.replaceAll('/', ''),
        pw2: _pwCtrl.text,
        birth: _birthCtrl.text,
        installment: _installment,
      );
      if (mounted) {
        _showResult(result);
      }
    } catch (e) {
      if (mounted) {
        String errMsg = e.toString();
        if (e is DioException && e.response != null) {
          final data = e.response!.data;
          if (data is Map) {
            errMsg = data['detail'] ?? data['message'] ?? data['error'] ?? data.toString();
          } else {
            errMsg = data.toString();
          }
        }
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Row(children: [
              Icon(Icons.error_outline, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text('결제 실패'),
            ]),
            content: SelectableText(errMsg),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('확인'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showResult(Map<String, dynamic> result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.check_circle, color: Colors.green, size: 28),
          SizedBox(width: 8),
          Text('결제 완료'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultRow('승인번호', result['auth_no']?.toString() ?? '-'),
            _resultRow('카드사', result['card_company']?.toString() ?? '-'),
            _resultRow('금액', '${result['amount']}원'),
            _resultRow('할부', _installment == '00' ? '일시불' : '$_installment개월'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearForm();
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _clearForm() {
    _amountCtrl.clear();
    _cardNoCtrl.clear();
    _expiryCtrl.clear();
    _pwCtrl.clear();
    _birthCtrl.clear();
    setState(() => _installment = '00');
  }

  // 카드번호 자동 공백 포맷
  String _formatCardNo(String value) {
    final digits = value.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a237e),
        title: const Text('수기결제', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard(
                title: '결제 금액',
                child: TextFormField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    hintText: '결제 금액 입력',
                    suffixText: '원',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  validator: (v) => v!.isEmpty ? '금액을 입력해주세요' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                title: '카드 정보',
                child: Column(
                  children: [
                    // 카드번호
                    TextFormField(
                      controller: _cardNoCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 19,
                      decoration: const InputDecoration(
                        labelText: '카드번호',
                        hintText: '0000 0000 0000 0000',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      onChanged: (v) {
                        final formatted = _formatCardNo(v);
                        if (formatted != v) {
                          _cardNoCtrl.value = TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(offset: formatted.length),
                          );
                        }
                      },
                      validator: (v) {
                        if (v!.isEmpty) return '카드번호를 입력해주세요';
                        if (v.replaceAll(' ', '').length < 15) return '카드번호가 올바르지 않습니다';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // 유효기간
                        Expanded(
                          child: TextFormField(
                            controller: _expiryCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            decoration: const InputDecoration(
                              labelText: '유효기간',
                              hintText: 'MM/YY',
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                            onChanged: (v) {
                              if (v.length == 2 && !v.contains('/')) {
                                _expiryCtrl.text = '$v/';
                                _expiryCtrl.selection = TextSelection.collapsed(offset: 3);
                              }
                            },
                            validator: (v) => v!.length < 5 ? '유효기간 입력 (MM/YY)' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 비밀번호
                        Expanded(
                          child: TextFormField(
                            controller: _pwCtrl,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            maxLength: 2,
                            decoration: const InputDecoration(
                              labelText: '비밀번호 앞 2자리',
                              hintText: '••',
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                            validator: (v) => v!.length < 2 ? '비밀번호 2자리' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 생년월일/사업자번호
                    TextFormField(
                      controller: _birthCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      decoration: const InputDecoration(
                        labelText: '생년월일(6자리) 또는 사업자번호(10자리)',
                        hintText: '900101 또는 1234567890',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: (v) {
                        if (v!.isEmpty) return '생년월일 또는 사업자번호 입력';
                        if (v.length != 6 && v.length != 10) return '6자리 또는 10자리 입력';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                title: '할부',
                child: DropdownButtonFormField<String>(
                  value: _installment,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: _installments.map((e) => DropdownMenuItem(
                    value: e['value'],
                    child: Text(e['label']!),
                  )).toList(),
                  onChanged: (v) => setState(() => _installment = v!),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _pay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1a237e),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('결제하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
