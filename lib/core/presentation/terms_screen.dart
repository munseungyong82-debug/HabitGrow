import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  final String title;
  final String content;

  const TermsScreen({
    super.key,
    required this.title,
    required this.content,
  });

  List<TextSpan> _parseText(String text) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'\[RED\](.*?)\[/RED\]', dotAll: true);
    int lastMatchEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.black87, height: 1.6, fontSize: 14),
        ));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, height: 1.6, fontSize: 14),
      ));
      lastMatchEnd = match.end;
    }
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.black87, height: 1.6, fontSize: 14),
      ));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    // 약관 화면은 사용자의 앱 테마(다크/라이트)와 무관하게 무조건 '흰색 바탕'으로 강제 고정합니다.
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: RichText(
            text: TextSpan(children: _parseText(content)),
          ),
        ),
      ),
    );
  }
}
