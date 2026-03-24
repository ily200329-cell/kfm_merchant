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
      if (mounted) _showResult(result);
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
              Icon(Icons.error_outline, color: Color(0xFFf43f5e), size: 26),
              SizedBox(width: 8),
              Text('결제 실패'),
            ]),
            content: SelectableText(errMsg,
                style: const TextStyle(fontSize: 14)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.check_circle, color: Color(0xFF059669), size: 28),
          SizedBox(width: 8),
          Text('결제 완료',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _resultRow('승인번호', result['auth_no']?.toString() ?? '-'),
            _resultRow('카드사', result['card_company']?.toString() ?? '-'),
            _resultRow('금액', '${result['amount']}원'),
            _resultRow('할부', _installment == '00' ? '일시불' : '${int.tryParse(_installment) ?? 0}개월'),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _clearForm();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a56db),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('확인'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
              width: 70,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF6b7280)))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: Color(0xFF111827)))),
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

  String _formatCardNo(String value) {
    final digits = value.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  InputDecoration _inputDec(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1a56db), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFf43f5e)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFf43f5e), width: 1.5),
      ),
      labelStyle: const TextStyle(color: Color(0xFF6b7280)),
      counterText: '',
    );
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
                const Text('수기결제',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827))),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 80),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 결제 금액
                    _card(
                      title: '결제 금액',
                      child: TextFormField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: _inputDec('결제 금액').copyWith(suffixText: '원'),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827)),
                        validator: (v) =>
                            v!.isEmpty ? '금액을 입력해주세요' : null,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 카드 정보
                    _card(
                      title: '카드 정보',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _cardNoCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 19,
                            decoration: _inputDec('카드번호', hint: '0000 0000 0000 0000'),
                            onChanged: (v) {
                              final formatted = _formatCardNo(v);
                              if (formatted != v) {
                                _cardNoCtrl.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(
                                      offset: formatted.length),
                                );
                              }
                            },
                            validator: (v) {
                              if (v!.isEmpty) return '카드번호를 입력해주세요';
                              if (v.replaceAll(' ', '').length < 15)
                                return '카드번호가 올바르지 않습니다';
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _expiryCtrl,
                                  keyboardType: TextInputType.number,
                                  maxLength: 5,
                                  decoration: _inputDec('유효기간', hint: 'MM/YY'),
                                  onChanged: (v) {
                                    if (v.length == 2 && !v.contains('/')) {
                                      _expiryCtrl.text = '$v/';
                                      _expiryCtrl.selection =
                                          TextSelection.collapsed(offset: 3);
                                    }
                                  },
                                  validator: (v) =>
                                      v!.length < 5 ? 'MM/YY 형식' : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _pwCtrl,
                                  obscureText: true,
                                  keyboardType: TextInputType.number,
                                  maxLength: 2,
                                  decoration: _inputDec('비밀번호 앞 2자리', hint: '••'),
                                  validator: (v) =>
                                      v!.length < 2 ? '2자리 입력' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _birthCtrl,
                            keyboardType: TextInputType.number,
                            maxLength: 10,
                            decoration: _inputDec('생년월일(6자리) 또는 사업자번호(10자리)',
                                hint: '900101 또는 1234567890'),
                            validator: (v) {
                              if (v!.isEmpty) return '생년월일 또는 사업자번호 입력';
                              if (v.length != 6 && v.length != 10)
                                return '6자리 또는 10자리 입력';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 할부
                    _card(
                      title: '할부',
                      child: DropdownButtonFormField<String>(
                        value: _installment,
                        decoration: _inputDec('').copyWith(labelText: null),
                        items: _installments
                            .map((e) => DropdownMenuItem(
                                  value: e['value'],
                                  child: Text(e['label']!,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF374151))),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _installment = v!),
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 결제 버튼
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _pay,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1a56db),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              const Color(0xFF1a56db).withOpacity(0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text('결제하기',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6b7280),
                  letterSpacing: 0.3)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
