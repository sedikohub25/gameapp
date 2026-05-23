import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/theme/app_theme.dart';

enum Command { forward, turnRight, turnLeft }

class EngineerBridgeScreen extends StatefulWidget {
  final String levelId;
  
  const EngineerBridgeScreen({super.key, required this.levelId});

  @override
  State<EngineerBridgeScreen> createState() => _EngineerBridgeScreenState();
}

class _EngineerBridgeScreenState extends State<EngineerBridgeScreen> {
  List<Command> sequence = [];
  int robotPosition = 0;
  int robotDirection = 0; // 0: right, 1: down, 2: left, 3: up
  final int targetPosition = 5;
  bool isRunning = false;
  String hint = "ساعد الروبوت على الوصول للجسر!";
  int _attemptCount = 0;
  bool _showHint = false;
  Timer? _stepTimer;

  // Grid configuration
  final int gridSize = 6;
  final List<Point> obstacles = [
    Point(2, 1),
    Point(3, 3),
  ];

  void _addCommand(Command cmd) {
    if (isRunning) return;
    setState(() => sequence.add(cmd));
  }

  void _runSequence() async {
    if (sequence.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف أوامر أولاً!')),
      );
      return;
    }

    setState(() {
      isRunning = true;
      robotPosition = 0;
      robotDirection = 0;
      hint = "جاري التنفيذ...";
      _attemptCount++;
      
      // Show hint after 3 failed attempts
      if (_attemptCount >= 3) {
        _showHint = true;
      }
    });

    for (int i = 0; i < sequence.length; i++) {
      var cmd = sequence[i];
      
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      
      setState(() {
        if (cmd == Command.forward) {
          robotPosition++;
          hint = "يتحرك للأمام...";
        } else if (cmd == Command.turnRight) {
          robotDirection = (robotDirection + 1) % 4;
          hint = "دوران لليمين...";
        } else if (cmd == Command.turnLeft) {
          robotDirection = (robotDirection - 1 + 4) % 4;
          hint = "دوران لليسار...";
        }
      });

      // Check if reached target
      if (robotPosition == targetPosition) {
        _showSuccess();
        return;
      }
      
      // Check if hit obstacle
      if (obstacles.any((obs) => obs.x == robotPosition && obs.y == 0)) {
        _showFail("اصطدمت بعقبة!");
        return;
      }
    }
    
    if (robotPosition != targetPosition) {
      _showFail("لم يصل الروبوت للهدف. حاول مرة أخرى!");
    }
  }

  void _showSuccess() {
    setState(() {
      isRunning = false;
      hint = "أحسنت! تم إصلاح الجسر.";
    });
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              "ممتاز يا مهندس!",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Tajawal', fontSize: 28, color: AppColors.primary),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.engineering, size: 80, color: AppColors.accent),
                const SizedBox(height: 20),
                const Text(
                  "لقد برمجت الروبوت بنجاح!",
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
    });
  }

  void _showFail(String message) {
    setState(() {
      isRunning = false;
      hint = message;
    });
  }

  void _resetSequence() {
    setState(() {
      sequence.clear();
      robotPosition = 0;
      robotDirection = 0;
      hint = "ساعد الروبوت على الوصول للجسر!";
    });
  }

  String _getHint() {
    return "جرب: أمام، أمام، أمام، أمام، أمام (5 مرات)";
  }

  IconData _getRobotIcon() {
    switch (robotDirection) {
      case 0: return Icons.arrow_forward; // Right
      case 1: return Icons.arrow_downward; // Down
      case 2: return Icons.arrow_back; // Left
      case 3: return Icons.arrow_upward; // Up
      default: return Icons.arrow_forward;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("جسر المهندس"),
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
      body: Column(
        children: [
          // Game Area
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.blue[50],
              child: Stack(
                children: [
                  // Path line
                  Positioned(
                    top: 150,
                    left: 40,
                    right: 40,
                    child: Divider(thickness: 8, color: Colors.grey[400]),
                  ),
                  
                  // Target flag
                  Positioned(
                    top: 120,
                    right: 20,
                    child: Column(
                      children: [
                        const Icon(Icons.flag, size: 60, color: Colors.green),
                        Text("الهدف", style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                  ),
                  
                  // Robot
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                    top: 130,
                    left: 40 + (robotPosition * ((MediaQuery.of(context).size.width - 80) / 5)),
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(width: 4, color: Colors.white),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 8),
                        ],
                      ),
                      child: Icon(
                        Icons.robot,
                        size: 45,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  
                  // Obstacles
                  ...obstacles.map((obs) => Positioned(
                    top: 130,
                    left: 40 + (obs.x * ((MediaQuery.of(context).size.width - 80) / 5)),
                    child: const Icon(Icons.warning, size: 50, color: Colors.red),
                  )),
                  
                  // Hint overlay
                  if (_showHint)
                    Positioned(
                      top: 20,
                      left: 20,
                      right: 20,
                      child: Container(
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
                    ),
                ],
              ),
            ),
          ),
          
          // Control Panel
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(
                    hint,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal',
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 15),
                  
                  // Command buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCommandButton(
                        "أمام",
                        Icons.arrow_forward,
                        Command.forward,
                        Colors.green,
                      ),
                      _buildCommandButton(
                        "يمين",
                        Icons.rotate_right,
                        Command.turnRight,
                        Colors.orange,
                      ),
                      _buildCommandButton(
                        "يسار",
                        Icons.rotate_left,
                        Command.turnLeft,
                        Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  
                  // Sequence display
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.all(10),
                        itemCount: sequence.length,
                        itemBuilder: (ctx, i) => Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _getCommandIcon(sequence[i]),
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.delete),
                        label: const Text("مسح"),
                        onPressed: isRunning ? null : _resetSequence,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow),
                        label: const Text("تشغيل"),
                        onPressed: isRunning ? null : _runSequence,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandButton(String label, IconData icon, Command cmd, Color color) {
    return GestureDetector(
      onTap: isRunning ? null : () => _addCommand(cmd),
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCommandIcon(Command cmd) {
    switch (cmd) {
      case Command.forward: return Icons.arrow_forward;
      case Command.turnRight: return Icons.rotate_right;
      case Command.turnLeft: return Icons.rotate_left;
    }
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }
}

class Point {
  final int x;
  final int y;
  Point(this.x, this.y);
}
