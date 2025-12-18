import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:tu_tien_game/screens/map/overplay/huyencanh/components/ui/rounder_button.dart';
import 'package:tu_tien_game/widgets/common/button_rounded.dart';

class CharacterNameInput extends StatefulWidget {
  final Function(String name) onConfirm;
  final String gender; // 'male' hoặc 'female'
  final VoidCallback? onCancel; // callback hủy

  const CharacterNameInput({
    Key? key,
    required this.onConfirm,
    required this.gender,
    this.onCancel,
  }) : super(key: key);

  @override
  State<CharacterNameInput> createState() => _CharacterNameInputState();
}

class _CharacterNameInputState extends State<CharacterNameInput> {
  final TextEditingController _controller = TextEditingController();

  static const List<String> _maleNames = [
    'Lý Tiêu Dao',
    'Tiêu Phong',
    'Đoàn Dự',
    'Hư Trúc',
    'Dương Quá',
    'Trương Vô Kỵ',
    'Lệnh Hồ Xung',
    'Quách Tĩnh',
    'Phong Thanh Dương',
    'Diệp Cô Thành',
  ];

  static const List<String> _femaleNames = [
    'Tiểu Long Nữ',
    'Vương Ngữ Yên',
    'Chu Chỉ Nhược',
    'Hoàng Dung',
    'Triệu Mẫn',
    'Nhậm Doanh Doanh',
    'Chu Bích',
    'Mộc Uyển Thanh',
    'Ngạo Tuyết',
    'Linh Nhi',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _randomName() {
    final names = widget.gender == 'male' ? _maleNames : _femaleNames;
    final random = math.Random();
    _controller.text = names[random.nextInt(names.length)];
  }

  void _confirm() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên nhân vật')),
      );
      return;
    }
    widget.onConfirm(name);

    // Chuyển trang
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushReplacementNamed('/homepage');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: const Alignment(0, 0.7),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 240,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple[200]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const SizedBox(height: 12), // chừa chỗ cho nút ×
                    Text(
                      'Đã chọn nhân vật: ${widget.gender}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    Text(
                      'Tên nhân vật',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      textAlign: TextAlign.center,
                      maxLength: 16,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Nhập tên',
                        filled: true,
                        fillColor: Colors.purple[50],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.purple[200]!),
                        ),
                        suffixIcon: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.casino,
                            color: Colors.purple[600],
                            size: 18,
                          ),
                          onPressed: _randomName,
                          tooltip: 'Random tên',
                        ),
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    RoundedButtonWidget(
                      text: 'Tạo nhân vật',
                      onPressed: _confirm,
                      startColor: const Color(0xFF42A5F5),
                      endColor: const Color(0xFF1976D2),
                      borderRadius: 12,
                    ),

                    // SizedBox(
                    //   width: double.infinity,
                    //   height: 36,
                    //   child: ElevatedButton(
                    //     onPressed: _confirm,
                    //     style: ElevatedButton.styleFrom(
                    //       backgroundColor: Colors.purple[600],
                    //       foregroundColor: Colors.white,
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(8),
                    //       ),
                    //       elevation: 1,
                    //     ),
                    //     child: const Text(
                    //       'OK',
                    //       style: TextStyle(
                    //         fontSize: 14,
                    //         fontWeight: FontWeight.bold,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),

                // Nút × ở góc trên bên phải
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      if (widget.onCancel != null) {
                        widget.onCancel!();
                      }
                    },
                    child: const Icon(
                      Icons.close,
                      color: Colors.purple,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
