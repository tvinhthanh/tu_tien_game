import 'dart:convert';
import 'dart:math';

/// Hàm random background từ JSON string
Map<String, dynamic> randomBackgroundFromJson(String jsonString) {
  final json = jsonDecode(jsonString);
  final backgrounds = json['backgrounds'] as List;
  
  if (backgrounds.isEmpty) {
    throw Exception('Không có background nào trong JSON');
  }
  
  final random = Random();
  final index = random.nextInt(backgrounds.length);
  
  return backgrounds[index] as Map<String, dynamic>;
}

// Ví dụ JSON:
// {
//   "backgrounds": [
//     {"id": "bg1", "imageUrl": "https://example.com/bg1.jpg"},
//     {"id": "bg2", "imageUrl": "https://example.com/bg2.jpg"}
//   ]
// }

// Cách dùng:
// final bg = randomBackgroundFromJson(jsonString);
// print(bg['imageUrl']);
// JSON data mẫu
const String backgroundJson = '''
{
  "backgrounds": [
    {
      "id": "bg1",
      "name": "Background 1",
      "imageUrl": "assets/images/backgrounds/bg-game-1.png",
      "color": "#4A90E2"
    },
    {
      "id": "bg2",
      "name": "Background 2",
      "imageUrl": "assets/images/backgrounds/bg-game-2.png",
      "color": "#0077BE"
    },
    {
      "id": "bg3",
      "name": "Background 3",
      "imageUrl": "assets/images/backgrounds/bg-game-3.png",
      "color": "#27AE60"
    },
    {
      "id": "bg4",
      "name": "Background 4",
      "imageUrl": "assets/images/backgrounds/bg-game-4.png",
      "color": "#F39C12"
    },
    {
      "id": "bg5",
      "name": "Background 5",
      "imageUrl": "assets/images/backgrounds/bg-game-5.png",
      "color": "#E74C3C"
    },
    {
      "id": "bg6",
      "name": "Background 6",
      "imageUrl": "assets/images/backgrounds/bg-game-6.png",
      "color": "#2C3E50"
    }
  ]
}
''';