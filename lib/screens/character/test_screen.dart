// lib/screens/test/player_test_screen.dart
import 'package:flutter/material.dart';
import 'package:tu_tien_game/components/characters/character_Load.dart';

/// Screen test player loader với giả lập API
class PlayerTestScreen extends StatefulWidget {
  const PlayerTestScreen({super.key});

  @override
  State<PlayerTestScreen> createState() => _PlayerTestScreenState();
}

class _PlayerTestScreenState extends State<PlayerTestScreen> {
  PlayerData? _player;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPlayer(); // Auto load khi vào màn
  }

  /// Giả lập gọi API
  Future<void> _fetchPlayer() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Giả lập API call (random player)
      final player = await FakeApiResponses.fetchPlayer();

      if (mounted) {
        setState(() {
          _player = player;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  /// Fetch player theo ID cụ thể
  Future<void> _fetchPlayerById(String id) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final player = await FakeApiResponses.fetchPlayerById(id);

      if (mounted) {
        setState(() {
          _player = player;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          if (_player != null)
            Positioned.fill(
              child: Image.asset(
                _player!.backgroundImagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.grey[300]);
                },
              ),
            )
          else
            Positioned.fill(
              child: Container(color: Colors.grey[300]),
            ),

          // Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Player API Test',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(2, 2),
                        blurRadius: 4,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Loading state
                if (_loading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                // Error state
                else if (_error != null)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Error: $_error',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchPlayer,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                // Success state
                else if (_player != null)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Character Image
                        Image.asset(
                          _player!.characterImagePath,
                          height: 200,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 200,
                              height: 200,
                              color: Colors.red[100],
                              child: const Center(
                                child: Icon(
                                  Icons.person_off,
                                  size: 100,
                                  color: Colors.red,
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Player Info Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              _buildInfoRow('ID', _player!.id),
                              _buildInfoRow('Tên', _player!.name),
                              _buildInfoRow(
                                'Giới tính',
                                _player!.gender == 'male' ? 'Nam' : 'Nữ',
                              ),
                              _buildInfoRow(
                                'Cấp độ',
                                'Level ${_player!.cultivationLevel}',
                              ),
                              _buildInfoRow(
                                'Cảnh giới',
                                _player!.currentRealm,
                              ),
                              _buildInfoRow(
                                'Tu vi',
                                '${_player!.power}',
                              ),
                              const Divider(color: Colors.white30),
                              _buildInfoRow(
                                'Kim cương',
                                _player!.starDisplay,
                              ),
                              _buildInfoRow(
                                'Vàng',
                                _player!.goldDisplay,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Image Paths
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.black38,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Auto Generated Paths:',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Character: ${_player!.characterImagePath}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Background: ${_player!.backgroundImagePath}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Expanded(
                    child: Center(
                      child: Text(
                        'No data',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                // Control Buttons
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Fetch Random Player
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loading ? null : _fetchPlayer,
                          icon: const Icon(Icons.shuffle),
                          label: const Text(
                            'Fetch Random Player (API)',
                            style: TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Quick Select Buttons
                      const Text(
                        'Fetch by ID:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _quickFetchButton(
                              'Nam L1',
                              'player_001',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickFetchButton(
                              'Nam L2',
                              'player_002',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickFetchButton(
                              'Nam L3',
                              'player_003',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _quickFetchButton(
                              'Nữ L1',
                              'player_004',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickFetchButton(
                              'Nữ L2',
                              'player_005',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _quickFetchButton(
                              'Nữ L3',
                              'player_006',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickFetchButton(String label, String playerId) {
    final isSelected = _player?.id == playerId;

    return ElevatedButton(
      onPressed: _loading ? null : () => _fetchPlayerById(playerId),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        backgroundColor: isSelected ? Colors.green : Colors.grey[700],
        foregroundColor: Colors.white,
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}