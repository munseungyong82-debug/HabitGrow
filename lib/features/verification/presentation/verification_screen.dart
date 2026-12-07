import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:habitgrow/features/home/data/user_challenge_repository.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  final String challengeId;
  final String challengeTitle;
  
  const VerificationScreen({
    super.key,
    required this.challengeId,
    required this.challengeTitle,
  });

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _commentController = TextEditingController();
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        if (!mounted) return;
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('이미지를 불러오지 못했습니다: $e')),
      );
    }
  }

  void _submitVerification() async {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 인증 사진을 등록해주세요!')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    // AI 검증 로직 시뮬레이션 다이얼로그 띄우기
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF171721),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFFE5D5B5), strokeWidth: 6),
                const SizedBox(height: 24),
                const Text('AI가 사진을 검증하고 있습니다...', 
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 8),
                Text('시계와 사물을 분석 중입니다.', 
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)
                ),
              ],
            ),
          ),
        );
      },
    );

    // AI 검증 시간 대기 (가짜 딜레이)
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    
    // Firestore 연동
    try {
      // lib/features/home/data/user_challenge_repository.dart 를 import 해야 함.
      await ref.read(userChallengeRepositoryProvider).verifyChallenge(widget.challengeId);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // 로딩 닫기
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('인증 실패: $e')),
      );
      setState(() {
        _isUploading = false;
      });
      return;
    }

    if (!mounted) return;
    Navigator.pop(context); // 로딩 닫기

    setState(() {
      _isUploading = false;
    });

    // 성공 다이얼로그
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E2C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(32),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Color(0xFFE5D5B5), size: 64),
              const SizedBox(height: 24),
              const Text('인증 성공!', 
                style: TextStyle(color: Color(0xFFE5D5B5), fontSize: 24, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 12),
              const Text('오늘의 습관 인증이 완료되었습니다!\n성장 포인트 +100 P가 적립되었어요! 🌱', 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14)
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(context); // 다이얼로그 닫기
                    Navigator.pop(context); // 인증 화면 닫기 (이전 화면으로)
                  },
                  child: const Text('확인', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showImageSourceActionSheet() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white),
              title: const Text('카메라로 촬영하기', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text('갤러리에서 선택하기', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr = DateFormat('a hh:mm', 'ko_KR').format(now);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('습관 인증하기', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 챌린지 정보
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5D5B5).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars, color: Color(0xFFE5D5B5), size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.challengeTitle, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('현재 시각: $timeStr', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 사진 영역
              const Text('인증 사진 첨부', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  // 웹에서는 갤러리가 안전함. 모바일에서는 바텀시트로 카메라/갤러리 선택 가능
                  _showImageSourceActionSheet();
                },
                child: Container(
                  width: double.infinity,
                  height: 280,
                  decoration: BoxDecoration(
                    color: const Color(0xFF171721),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12, width: 2),
                    image: _imageBytes != null 
                        ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _imageBytes == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 48, color: Colors.white.withOpacity(0.2)),
                            const SizedBox(height: 16),
                            const Text('터치하여 사진 업로드', style: TextStyle(color: Colors.white54, fontSize: 14)),
                          ],
                        )
                      : null,
                ),
              ),
              if (_imageBytes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Align(
                    alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _showImageSourceActionSheet,
                        icon: const Icon(Icons.refresh, color: Color(0xFFE5D5B5), size: 16),
                        label: const Text('사진 다시 고르기', style: TextStyle(color: Color(0xFFE5D5B5))),
                      ),
                  ),
                ),

              const SizedBox(height: 24),

              // 한줄 메모
              const Text('한줄 다짐 (선택)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _commentController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: '오늘도 성공! 뿌듯하네요.',
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: const Color(0xFF1E1E2C),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE5D5B5)),
                  ),
                ),
                maxLines: 2,
              ),

              const SizedBox(height: 48),

              // 제출 버튼
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE5D5B5),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isUploading ? null : _submitVerification,
                  child: const Text('인증 완료하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
