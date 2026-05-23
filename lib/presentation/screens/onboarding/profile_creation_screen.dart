import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/user_profile.dart';
import '../../core/theme/app_theme.dart';

class ProfileCreationScreen extends StatefulWidget {
  const ProfileCreationScreen({super.key});

  @override
  State<ProfileCreationScreen> createState() => _ProfileCreationScreenState();
}

class _ProfileCreationScreenState extends State<ProfileCreationScreen> {
  final _nameController = TextEditingController();
  int _selectedAvatar = 1;
  
  // Placeholder for Hive box (will be initialized in real app)
  // final Box<UserProfile> _profileBox = Hive.box<UserProfile>('profile');

  void _saveProfile() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء كتابة اسمك يا بطل!')),
      );
      return;
    }

    // In a real implementation, we would save to Hive here
    // final profile = UserProfile(
    //   name: _nameController.text,
    //   avatarId: _selectedAvatar,
    //   unlockedLevels: [1],
    //   lastLoginDate: DateTime.now(),
    // );
    // await _profileBox.put('current_user', profile);

    print('Profile created: ${_nameController.text}, Avatar: $_selectedAvatar');
    
    // Navigate to hub (placeholder)
    Navigator.pushReplacementNamed(context, '/hub');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Fennec Fox Mascot Placeholder
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.3),
                  shape: BoxShape.circle,
                  border: Border.all(width: 4, color: AppColors.primary),
                ),
                child: const Icon(
                  Icons.pets,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "مرحباً بك في أساطير الفَنَك!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "من أنت يا بطل؟",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  color: AppColors.textDark,
                  fontFamily: 'Tajawal',
                ),
              ),
              const SizedBox(height: 40),
              
              // Avatar Selection
              const Text(
                "اختر شخصيتك:",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [1, 2, 3].map((id) => GestureDetector(
                  onTap: () => setState(() => _selectedAvatar = id),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _selectedAvatar == id ? AppColors.accent : Colors.grey[300],
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 4,
                        color: _selectedAvatar == id ? AppColors.primary : Colors.grey,
                      ),
                    ),
                    child: Icon(
                      Icons.face,
                      size: 40,
                      color: _selectedAvatar == id ? Colors.white : Colors.grey[700],
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 40),
              
              // Name Input
              TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                decoration: const InputDecoration(
                  hintText: "اكتب اسمك هنا...",
                  prefixIcon: Icon(Icons.person, color: AppColors.primary),
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontFamily: 'Tajawal',
                ),
                maxLength: 20,
              ),
              const SizedBox(height: 50),
              
              // Start Button
              ElevatedButton(
                onPressed: _saveProfile,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                  child: Text(
                    "ابدأ المغامرة!",
                    style: TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
