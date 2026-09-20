import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RefundScreen extends ConsumerStatefulWidget {
  final int currentPoints;
  const RefundScreen({super.key, required this.currentPoints});

  @override
  ConsumerState<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends ConsumerState<RefundScreen> {
  final _currencyFormat = NumberFormat('#,###');
  final _formKey = GlobalKey<FormState>();
  
  String _bankName = '';
  String _accountNumber = '';
  int _refundAmount = 0;
  bool _isLoading = false;

  Future<void> _processRefund() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_refundAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('환급 금액을 올바르게 입력해주세요.')));
      return;
    }

    if (_refundAmount > widget.currentPoints) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('보유 포인트보다 많은 금액을 환급할 수 없습니다.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final batch = FirebaseFirestore.instance.batch();
        final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
        
        // 1. 포인트 차감
        batch.update(userRef, {'points': FieldValue.increment(-_refundAmount)});
        
        // 2. 결제 내역 기록 (refund)
        final txRef = userRef.collection('transactions').doc();
        batch.set(txRef, {
          'id': txRef.id,
          'amount': _refundAmount,
          'type': 'refund',
          'title': '포인트 현금 환급',
          'bankName': _bankName,
          'accountNumber': _accountNumber,
          'createdAt': FieldValue.serverTimestamp(),
          'status': 'pending', // 처리 대기중
        });

        await batch.commit();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('환급 신청이 완료되었습니다. (영업일 기준 1~2일 소요)')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('환급 신청 실패: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171721),
        title: const Text('환급 신청', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text('환급 가능 포인트', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text(
                        '${_currencyFormat.format(widget.currentPoints)} P',
                        style: const TextStyle(color: Color(0xFFE5D5B5), fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                const Text('환급받을 계좌 정보', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('은행명 (예: 신한은행)'),
                  validator: (value) => value!.isEmpty ? '은행명을 입력하세요' : null,
                  onSaved: (value) => _bankName = value!,
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('계좌번호 (- 제외)'),
                  validator: (value) => value!.isEmpty ? '계좌번호를 입력하세요' : null,
                  onSaved: (value) => _accountNumber = value!,
                ),
                const SizedBox(height: 32),
                
                const Text('환급 신청 금액', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('금액 입력 (P)').copyWith(
                    suffixText: 'P',
                    suffixStyle: const TextStyle(color: Color(0xFFE5D5B5)),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return '금액을 입력하세요';
                    final amount = int.tryParse(value);
                    if (amount == null || amount <= 0) return '올바른 금액을 입력하세요';
                    if (amount > widget.currentPoints) return '보유 포인트를 초과할 수 없습니다';
                    return null;
                  },
                  onSaved: (value) => _refundAmount = int.parse(value!),
                ),
                const SizedBox(height: 48),

                ElevatedButton(
                  onPressed: _isLoading ? null : _processRefund,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text('환급 신청하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: const Color(0xFF1E1E2C),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5D5B5))),
    );
  }
}
