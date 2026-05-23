import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/onboarding/profile_creation_screen.dart';
import 'presentation/screens/minigames/voice_spell_screen.dart';
import 'presentation/screens/minigames/engineer_bridge_screen.dart';
import 'presentation/screens/minigames/wisdom_lab_screen.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive (commented out for now since we don't have Flutter SDK)
  // await Hive.initFlutter();
  // Hive.registerAdapter(UserProfileAdapter());
  // await Hive.openBox<UserProfile>('profile');
  
  runApp(const ProviderScope(child: LegendsOfFennecApp()));
}

class LegendsOfFennecApp extends StatelessWidget {
  const LegendsOfFennecApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أساطير الفَنَك',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const ProfileCreationScreen(),
        '/hub': (context) => const GameHubScreen(),
        '/voice-spell': (context) => VoiceSpellScreen(targetWord: 'قَلَمٌ', levelId: 'voice_1'),
        '/engineer-bridge': (context) => EngineerBridgeScreen(levelId: 'engineer_1'),
        '/wisdom-lab': (context) => WisdomLabScreen(levelId: 'wisdom_1'),
      },
    );
  }
}

// Placeholder hub screen
class GameHubScreen extends StatelessWidget {
  const GameHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("مدينة الحكمة")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "مرحباً بك في مدينة الحكمة!\nاختر تحدياً لتبدأ المغامرة.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontFamily: 'Tajawal'),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.mic),
              label: const Text("تعويذة الصوت"),
              onPressed: () => Navigator.pushNamed(context, '/voice-spell'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.engineering),
              label: const Text("جسر المهندس"),
              onPressed: () => Navigator.pushNamed(context, '/engineer-bridge'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.science),
              label: const Text("مختبر الحكمة"),
              onPressed: () => Navigator.pushNamed(context, '/wisdom-lab'),
            ),
          ],
        ),
      ),
    );
  }
}
