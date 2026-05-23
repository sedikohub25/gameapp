import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:math';

class VoiceSpellGame extends FlameGame with HasCollisionDetection {
  final String targetWord;
  final VoidCallback onSuccess;
  final VoidCallback onFail;
  
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _currentInput = "";
  double _accuracy = 0.0;
  bool _hasWon = false;

  VoiceSpellGame({
    required this.targetWord,
    required this.onSuccess,
    required this.onFail,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _speech = stt.SpeechToText();
    
    final available = await _speech.initialize(
      onError: (error) => debugPrint("Speech Error: $error"),
      onStatus: (status) => debugPrint("Speech Status: $status"),
    );
    
    if (!available) {
      debugPrint("Speech recognition not available");
    }
  }

  Future<void> toggleListening() async {
    if (_hasWon) return;
    
    if (!_isListening) {
      _isListening = await _speech.listen(
        onResult: (result) {
          _currentInput = result.recognizedWords;
          _calculateAccuracy();
        },
        localeId: 'ar_SA', // Arabic Saudi Arabia
        listenFor: const Duration(seconds: 5),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      );
      
      if (!_isListening) {
        debugPrint("Failed to start listening");
      }
    } else {
      await _speech.stop();
      _isListening = false;
    }
  }

  void _calculateAccuracy() {
    if (_hasWon) return;

    // Remove diacritics (Tashkeel) for comparison
    String cleanInput = _currentInput.replaceAll(RegExp(r'[\u064B-\u0652]'), '').trim();
    String cleanTarget = targetWord.replaceAll(RegExp(r'[\u064B-\u0652]'), '').trim();

    if (cleanInput == cleanTarget) {
      _accuracy = 100.0;
      _hasWon = true;
      onSuccess();
      return;
    }

    // Calculate similarity percentage
    int matches = 0;
    int maxLength = max(cleanInput.length, cleanTarget.length);
    int minLength = min(cleanInput.length, cleanTarget.length);

    for (int i = 0; i < minLength; i++) {
      if (cleanInput[i] == cleanTarget[i]) {
        matches++;
      }
    }

    _accuracy = maxLength > 0 ? (matches / maxLength) * 100 : 0.0;

    // Consider it a success if accuracy is above 80%
    if (_accuracy >= 80.0 && cleanInput.isNotEmpty) {
      _hasWon = true;
      onSuccess();
    }
  }

  void resetGame() {
    _currentInput = "";
    _accuracy = 0.0;
    _hasWon = false;
    _isListening = false;
    _speech.stop();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final size = this.size;
    
    // Draw background gradient
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.purple.shade900, Colors.orange.shade800],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);

    // Draw target word with diacritics
    final targetTextPainter = TextPainter(
      text: TextSpan(
        text: targetWord,
        style: const TextStyle(
          fontSize: 72,
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontFamily: 'Tajawal',
          shadows: [Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    targetTextPainter.layout();
    targetTextPainter.paint(
      canvas,
      Offset(size.x / 2 - targetTextPainter.width / 2, 80),
    );

    // Draw instruction
    final instructionPainter = TextPainter(
      text: const TextSpan(
        text: "اقرأ الكلمة بصوت عالٍ",
        style: TextStyle(
          fontSize: 28,
          color: Colors.white70,
          fontFamily: 'Tajawal',
        ),
      ),
      textDirection: TextDirection.rtl,
    );
    instructionPainter.layout();
    instructionPainter.paint(
      canvas,
      Offset(size.x / 2 - instructionPainter.width / 2, 170),
    );

    // Draw current input or placeholder
    final inputText = _currentInput.isEmpty ? "اضغط على الميكروفون وابدأ بالقراءة..." : _currentInput;
    final inputPainter = TextPainter(
      text: TextSpan(
        text: inputText,
        style: TextStyle(
          fontSize: 42,
          color: _hasWon ? Colors.greenAccent : _accuracy > 50 ? Colors.yellow : Colors.white,
          fontWeight: FontWeight.bold,
          fontFamily: 'Tajawal',
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );
    inputPainter.layout(minWidth: size.x - 100);
    inputPainter.paint(
      canvas,
      Offset(size.x / 2 - inputPainter.width / 2, 250),
    );

    // Draw accuracy meter
    if (_currentInput.isNotEmpty && !_hasWon) {
      final accuracyText = TextPainter(
        text: TextSpan(
          text: "الدقة: ${_accuracy.toStringAsFixed(0)}%",
          style: const TextStyle(
            fontSize: 32,
            color: Colors.white,
            fontFamily: 'Tajawal',
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      accuracyText.layout();
      accuracyText.paint(
        canvas,
        Offset(size.x / 2 - accuracyText.width / 2, 350),
      );

      // Draw progress bar
      final barWidth = size.x - 100;
      final barHeight = 30.0;
      final barX = (size.x - barWidth) / 2;
      final barY = 400.0;

      // Background bar
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth, barHeight),
        Paint()..color = Colors.white30,
      );

      // Progress bar
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barWidth * (_accuracy / 100), barHeight),
        Paint()..color = _accuracy > 80 ? Colors.green : _accuracy > 50 ? Colors.orange : Colors.red,
      );
    }

    // Draw success message
    if (_hasWon) {
      final successPainter = TextPainter(
        text: const TextSpan(
          text: "أحسنت! إجابة صحيحة!",
          style: TextStyle(
            fontSize: 48,
            color: Colors.greenAccent,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
            shadows: [Shadow(color: Colors.black, blurRadius: 8)],
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      successPainter.layout();
      successPainter.paint(
        canvas,
        Offset(size.x / 2 - successPainter.width / 2, size.y / 2),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Game logic updates can go here
  }
}
