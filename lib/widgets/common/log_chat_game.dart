import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/characters/info/character_process_log.dart';

class LogChatGame extends FlameGame {
  late final LogChatComponent logChat;
  final double chatHeight;

  LogChatGame({this.chatHeight = 300});

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    logChat = LogChatComponent(chatHeight: chatHeight, maxLogs: 50);
    add(logChat);
  }

  // Wrapper methods để dễ sử dụng
  void addLog(String message, [LogType type = LogType.normal]) {
    logChat.addLog(message, type);
  }

  void clearLogs() {
    logChat.clearLogs();
  }
}
