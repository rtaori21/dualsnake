/// Snake Duel - Settings Screen
/// 
/// Provides options for sound effects, music, and other game settings.
/// Settings are persisted locally using SharedPreferences.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created settings screen with sound/music toggles
///   - Added vibration toggle
///   - Implemented local persistence

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/theme.dart';
import '../widgets/animated_background.dart';

/// Settings screen with audio and game options
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _vibrationEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      _soundEnabled = prefs.getBool('soundEnabled') ?? true;
      _musicEnabled = prefs.getBool('musicEnabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: GameColors.textPrimary,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'SETTINGS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance the back button
                    ],
                  ),
                ),
                
                if (_isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: GameColors.neonGreen,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Audio Section
                          _buildSectionHeader(
                            icon: Icons.volume_up,
                            title: 'AUDIO',
                          ),
                          const SizedBox(height: 16),
                          
                          _buildSettingTile(
                            icon: Icons.music_note,
                            title: 'Background Music',
                            subtitle: 'Play music during gameplay',
                            value: _musicEnabled,
                            onChanged: (value) {
                              setState(() => _musicEnabled = value);
                              _saveSetting('musicEnabled', value);
                            },
                            color: GameColors.neonPink,
                          ),
                          
                          const SizedBox(height: 12),
                          
                          _buildSettingTile(
                            icon: Icons.volume_up,
                            title: 'Sound Effects',
                            subtitle: 'Play sounds for actions',
                            value: _soundEnabled,
                            onChanged: (value) {
                              setState(() => _soundEnabled = value);
                              _saveSetting('soundEnabled', value);
                            },
                            color: GameColors.neonBlue,
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Haptics Section
                          _buildSectionHeader(
                            icon: Icons.vibration,
                            title: 'HAPTICS',
                          ),
                          const SizedBox(height: 16),
                          
                          _buildSettingTile(
                            icon: Icons.vibration,
                            title: 'Vibration',
                            subtitle: 'Vibrate on collisions',
                            value: _vibrationEnabled,
                            onChanged: (value) {
                              setState(() => _vibrationEnabled = value);
                              _saveSetting('vibrationEnabled', value);
                            },
                            color: GameColors.neonOrange,
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Game Info Section
                          _buildSectionHeader(
                            icon: Icons.info_outline,
                            title: 'ABOUT',
                          ),
                          const SizedBox(height: 16),
                          
                          _buildInfoTile(
                            icon: Icons.sports_esports,
                            title: 'Snake Duel',
                            subtitle: 'Version 1.0.0',
                          ),
                          
                          const SizedBox(height: 12),
                          
                          _buildInfoTile(
                            icon: Icons.code,
                            title: 'Built with',
                            subtitle: 'Flutter & Flame Engine',
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Reset Button
                          Center(
                            child: TextButton.icon(
                              onPressed: _showResetDialog,
                              icon: const Icon(
                                Icons.restart_alt,
                                color: GameColors.danger,
                              ),
                              label: const Text(
                                'RESET ALL SETTINGS',
                                style: TextStyle(
                                  color: GameColors.danger,
                                  letterSpacing: 2,
                                ),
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
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: GameColors.neonGreen,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: GameColors.neonGreen,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GameColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? color.withOpacity(0.5) : GameColors.gridLine,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: value ? color.withOpacity(0.2) : GameColors.gridBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: value ? color : GameColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: GameColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: GameColors.textSecondary.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: color,
            activeTrackColor: color.withOpacity(0.3),
            inactiveThumbColor: GameColors.textSecondary,
            inactiveTrackColor: GameColors.gridLine,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GameColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: GameColors.gridLine,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: GameColors.gridBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: GameColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: GameColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: GameColors.textSecondary.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GameColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: GameColors.danger,
            width: 2,
          ),
        ),
        title: const Text(
          'RESET SETTINGS?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameColors.danger,
            letterSpacing: 2,
          ),
        ),
        content: const Text(
          'This will restore all settings to their default values.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: GameColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: GameColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('soundEnabled', true);
              await prefs.setBool('musicEnabled', true);
              await prefs.setBool('vibrationEnabled', true);
              
              setState(() {
                _soundEnabled = true;
                _musicEnabled = true;
                _vibrationEnabled = true;
              });
              
              if (mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Settings reset to defaults'),
                    backgroundColor: GameColors.neonGreen,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GameColors.danger,
            ),
            child: const Text('RESET'),
          ),
        ],
      ),
    );
  }
}

