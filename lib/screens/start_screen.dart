// start_screen.dart
import 'package:flutter/material.dart';
import 'package:tu_tien_game/utils/app_colors.dart';
import 'package:tu_tien_game/utils/random_background.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  Map<String, dynamic>? _currentBackground;

  @override
  void initState() {
    super.initState();
    _loadRandomBackground();
  }

  void _loadRandomBackground() {
    setState(() {
      _currentBackground = randomBackgroundFromJson(backgroundJson);
    });
  }

  Color _getBackgroundColor() {
    if (_currentBackground?['color'] != null) {
      final colorHex = _currentBackground!['color'] as String;
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    }
    return AppColors.gray500;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          if (_currentBackground != null)
            Image.asset(
              _currentBackground!['imageUrl'] as String,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: _getBackgroundColor());
              },
            )
          else
            Container(color: AppColors.gray500),

          // Overlay
          Container(color: AppColors.blackA24),

          // Content
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: ElevatedButton(
                  // onPressed: () {
                  //   // TODO: Navigate to HomePage
                  //   Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  //       builder: (_) => GameWidget(game: CreateCharacterScreen()),
                  //     ),
                  //   );
                  // },
                  onPressed: () {
                    Navigator.pushNamed(context, '/create-character');
                  },

                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 20,
                    ),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.primarySwatch,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Start',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
