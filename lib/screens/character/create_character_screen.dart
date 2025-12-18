import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/characters/effects/create_character.dart';
// import 'package:tu_tien_game/components/characters/effects/create_character.dart';
import 'package:tu_tien_game/widgets/character/character_name_input.dart';

class CreateCharacterScreen extends StatefulWidget {
  const CreateCharacterScreen({Key? key}) : super(key: key);

  @override
  State<CreateCharacterScreen> createState() => _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends State<CreateCharacterScreen> {
  late final CreateCharacter _game;
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    _game = CreateCharacter(
      bootDelay: const Duration(seconds: 2), // hoặc 3s → Duration(seconds: 3)
      onGenderSelected: (gender) {
        setState(() => _selectedGender = gender);
      },
    );
  }

  void _onConfirmName(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nhân vật: $name ($_selectedGender)')),
    );
    setState(() => _selectedGender = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        alignment: Alignment.center,
        children: [
          GameWidget(game: _game),

          if (_selectedGender != null)
            Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: CharacterNameInput(
                gender: _selectedGender!,
                onConfirm: _onConfirmName,
                onCancel: () {
                  setState(() {
                    _selectedGender = null;
                  });
                },
              ),
            ),
        ],
      ),
    );
  }
}
