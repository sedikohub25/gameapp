import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_theme.dart';

class WisdomLabScreen extends StatefulWidget {
  final String levelId;
  
  const WisdomLabScreen({super.key, required this.levelId});

  @override
  State<WisdomLabScreen> createState() => _WisdomLabScreenState();
}

class _WisdomLabScreenState extends State<WisdomLabScreen> {
  double blueAmount = 0.0;
  double redAmount = 0.0;
  double yellowAmount = 0.0;
  
  // Target fractions (can be customized per level)
  final double targetBlue = 0.25;  // 1/4
  final double targetRed = 0.75;   // 3/4
  final double tolerance = 0.1;    // 10% tolerance for child-friendly gameplay
  
  late ConfettiController _confettiController;
  int _attemptCount = 0;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  bool get isCorrect {
    // Check if total is approximately 1.0 (full flask)
    double total = blueAmount + redAmount + yellowAmount;
    if ((total - 1.0).abs() > tolerance) return false;
    
    // Check individual fractions
    return (blueAmount - targetBlue).abs() <= tolerance &&
           (redAmount - targetRed).abs() <= tolerance;
  }

  void _checkAnswer() {
    setState(() {
      _attemptCount++;
      if (_attemptCount >= 3) {
        _showHint = true;
      }
    });

    if (isCorrect) {
      _confettiController.play();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _showSuccessDialog();
      });
    } else {
      _showIncorrectDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "يا له من حكيم!",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Tajawal', fontSize: 28, color: AppColors.primary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.science, size: 80, color: AppColors.accent),
            const SizedBox(height: 20),
            const Text(
              "لقد خلطت الجرعة الصحيحة!",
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
              Navigator.of(context).pop(true);
            },
            child: const Text("تابع", style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  void _showIncorrectDialog() {
    double total = blueAmount + redAmount;
    String message = "الخليط غير صحيح.\n";
    
    if ((total - 1.0).abs() > tolerance) {
      if (total < 1.0) {
        message += "أضف المزيد ليكتمل القارورة!";
      } else {
        message += "الخليط أكثر من اللازم!";
      }
    } else {
      message += "تحقق من النسب المطلوبة.";
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("حاول مرة أخرى", style: TextStyle(fontFamily: 'Tajawal')),
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("حسناً", style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  String _getHint() {
    return "تذكر: نحتاج 1 جزء أزرق و 3 أجزاء حمراء (المجموع 4 أجزاء)";
  }

  void _resetMixture() {
    setState(() {
      blueAmount = 0.0;
      redAmount = 0.0;
      yellowAmount = 0.0;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("مختبر الحكمة"),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline, size: 30),
            onPressed: () {
              setState(() => _showHint = !_showHint);
              _attemptCount++;
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    "اخلط الجرعة الصحيحة:",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal',
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildFractionChip("1/4", Colors.blue),
                      const Text(" + ", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      _buildFractionChip("3/4", Colors.red),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Flask visualization
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Flask outline
                      Container(
                        width: 120,
                        height: 300,
                        decoration: BoxDecoration(
                          border: Border.all(width: 6, color: Colors.grey[800]!),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(60),
                            bottomRight: Radius.circular(60),
                          ),
                        ),
                      ),
                      
                      // Liquids
                      Container(
                        width: 108,
                        height: 300,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(54),
                            bottomRight: Radius.circular(54),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // Red potion (bottom layer)
                            FractionallySizedBox(
                              heightFactor: redAmount,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(54),
                                    bottomRight: Radius.circular(54),
                                  ),
                                ),
                              ),
                            ),
                            
                            // Blue potion (top layer)
                            Positioned(
                              bottom: redAmount * 300,
                              child: FractionallySizedBox(
                                heightFactor: blueAmount,
                                child: Container(
                                  width: 108,
                                  height: blueAmount * 300,
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.8),
                                  ),
                                ),
                              ),
                            ),
                            
                            // Yellow potion (if used)
                            if (yellowAmount > 0)
                              Positioned(
                                bottom: (redAmount + blueAmount) * 300,
                                child: FractionallySizedBox(
                                  heightFactor: yellowAmount,
                                  child: Container(
                                    width: 108,
                                    height: yellowAmount * 300,
                                    decoration: BoxDecoration(
                                      color: Colors.yellow.withOpacity(0.8),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      // Measurement lines
                      Positioned(
                        right: 10,
                        top: 0,
                        bottom: 0,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (int i = 1; i <= 4; i++)
                              Text(
                                "$i/4",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Hint display
            if (_showHint)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent, width: 2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: AppColors.secondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _getHint(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            
            const SizedBox(height: 20),
            
            // Sliders
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildSliderRow(
                      "الأزرق",
                      blueAmount,
                      Colors.blue,
                      (val) => setState(() {
                        blueAmount = val;
                        if (blueAmount + redAmount > 1.0) {
                          redAmount = 1.0 - blueAmount;
                        }
                      }),
                    ),
                    
                    _buildSliderRow(
                      "الأحمر",
                      redAmount,
                      Colors.red,
                      (val) => setState(() {
                        redAmount = val;
                        if (blueAmount + redAmount > 1.0) {
                          blueAmount = 1.0 - redAmount;
                        }
                      }),
                    ),
                    
                    // Current mixture info
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Text(
                            "الأزرق: ${(blueAmount * 4).toInt()}/4",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                          Text(
                            "الأحمر: ${(redAmount * 4).toInt()}/4",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                          Text(
                            "المجموع: ${((blueAmount + redAmount) * 4).toInt()}/4",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text("إعادة"),
                  onPressed: _resetMixture,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text("تحقق"),
                  onPressed: _checkAnswer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildFractionChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        border: Border.all(color: color, width: 3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: color,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }

  Widget _buildSliderRow(String label, double value, Color color, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Slider(
              value: value,
              min: 0.0,
              max: 1.0,
              divisions: 4,
              activeColor: color,
              inactiveColor: color.withOpacity(0.3),
              label: ((value * 4).toInt()).toString(),
              onChanged: onChanged,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              "${(value * 4).toInt()}/4",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
}
