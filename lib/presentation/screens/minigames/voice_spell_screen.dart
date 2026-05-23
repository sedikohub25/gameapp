import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:confetti/confetti.dart';
import '../../games/voice_spell/voice_spell_game.dart';
import '../../core/theme/app_theme.dart';

class VoiceSpellScreen extends StatefulWidget {
  final String targetWord;
  final String levelId;

  const VoiceSpellScreen({
    super.key,
    required this.targetWord,
    required this.levelId,
  });

  @override
  State<VoiceSpellScreen> createState() => _VoiceSpellScreenState();
}

class _VoiceSpellScreenState extends State<VoiceSpellScreen> {
  late VoiceSpellGame _game;
  late ConfettiController _confettiController;
  bool _showHint = false;
  int _attemptCount = 0;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _initGame();
  }

  void _initGame() {
    _game = VoiceSpellGame(
      targetWord: widget.targetWord,
      onSuccess: _handleSuccess,
      onFail: _handleFail,
    );
  }

  void _handleSuccess() {
    setState(() {
      _attemptCount = 0; // Reset attempts on success
      _showHint = false;
    });
    _confettiController.play();
    
    // Show success dialog after delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _showSuccessDialog();
      }
    });
  }

  void _handleFail() {
    setState(() {
      _attemptCount++;
      // Show hint after 3 failed attempts
      if (_attemptCount >= 3) {
        _showHint = true;
      }
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "أحسنت يا بطل!",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Tajawal', fontSize: 28, color: AppColors.primary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 80, color: Colors.amber),
            const SizedBox(height: 20),
            const Text(
              "لقد نطقت الكلمة بشكل صحيح!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontFamily: 'Tajawal'),
            ),
            const SizedBox(height: 10),
            Text(
              "+3 نجوم",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(true); // Return to hub with success
            },
            child: const Text("تابع", style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  String _getHint() {
    // Provide hints based on the target word
    Map<String, String> hints = {
      "قَلَمٌ": "أداة نكتب بها على الورق",
      "كِتَابٌ": "نقرأ فيه القصص والمعلومات",
      "مَدْرَسَةٌ": "مكان نتعلم فيه",
      "تَفَّاحَةٌ": "فاكهة حمراء أو خضراء",
      "سَيَّارَةٌ": "وسيلة نقل لها أربع عجلات",
    };
    return hints[widget.targetWord] ?? "حاول الاستماع جيداً للنطق الصحيح";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          
          // Listen Button Overlay
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () => _game.toggleListening(),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: _game._isListening ? Colors.red : AppColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(width: 6, color: Colors.white),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Icon(
                    _game._isListening ? Icons.mic : Icons.mic_none,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          
          // Hint Button
          Positioned(
            top: 60,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.lightbulb_outline, size: 40, color: AppColors.accent),
              onPressed: () {
                setState(() => _showHint = !_showHint);
                _attemptCount++; // Count hint usage as an attempt
              },
            ),
          ),
          
          // Hint Display
          if (_showHint)
            Positioned(
              top: 130,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accent, width: 3),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb, color: AppColors.secondary, size: 30),
                        const SizedBox(width: 10),
                        const Text(
                          "تلميح:",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getHint(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontFamily: 'Tajawal',
                        color: AppColors.textDark,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
            ),
          
          // Confetti Effect
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                AppColors.primary,
                AppColors.secondary,
                AppColors.accent,
                Colors.green,
                Colors.yellow,
              ],
              shouldLoop: false,
            ),
          ),
          
          // Back Button
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 35, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _game.resetGame();
    super.dispose();
  }
}
