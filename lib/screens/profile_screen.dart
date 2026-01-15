/// Snake Duel - Profile Screen
/// 
/// Displays player profile with stats, allows editing display name,
/// and provides sign-in/sign-out options.
/// 
/// CHANGE LOG:
/// - 2025-12-27: Initial creation by AI Agent
///   - Created profile screen with stats display
///   - Added name editing functionality

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/animated_background.dart';

/// Player profile screen
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    final authProvider = context.read<AuthProvider>();
    _nameController.text = authProvider.currentPlayer?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveName() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.updateDisplayName(_nameController.text.trim());
    
    setState(() {
      _isEditing = false;
    });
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
                          'PROFILE',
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
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        final player = authProvider.currentPlayer;
                        if (player == null) {
                          return const Center(
                            child: Text('Not signed in'),
                          );
                        }
                        
                        return Column(
                          children: [
                            // Avatar
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: GameColors.neonGreen,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: GameColors.neonGreen.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: player.photoUrl != null
                                    ? Image.network(
                                        player.photoUrl!,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        color: GameColors.surface,
                                        child: const Icon(
                                          Icons.person,
                                          size: 60,
                                          color: GameColors.neonGreen,
                                        ),
                                      ),
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Name
                            if (_isEditing)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 200,
                                    child: TextField(
                                      controller: _nameController,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      decoration: const InputDecoration(
                                        border: UnderlineInputBorder(),
                                      ),
                                      onSubmitted: (_) => _saveName(),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _saveName,
                                    icon: const Icon(
                                      Icons.check,
                                      color: GameColors.neonGreen,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    player.displayName,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        _isEditing = true;
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.edit,
                                      color: GameColors.textSecondary,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            
                            // Guest badge
                            if (player.isGuest)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: GameColors.neonOrange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'GUEST ACCOUNT',
                                  style: TextStyle(
                                    color: GameColors.neonOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            
                            const SizedBox(height: 40),
                            
                            // Stats
                            _buildStatsGrid(player),
                            
                            const SizedBox(height: 40),
                            
                            // Sign in with Google button
                            if (player.isGuest)
                              OutlinedButton.icon(
                                onPressed: () {
                                  authProvider.signInWithGoogle();
                                },
                                icon: const Icon(Icons.login),
                                label: const Text('SIGN IN WITH GOOGLE'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: GameColors.neonBlue,
                                  side: const BorderSide(
                                    color: GameColors.neonBlue,
                                  ),
                                ),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: () {
                                  authProvider.signOut();
                                  Navigator.of(context).pop();
                                },
                                icon: const Icon(Icons.logout),
                                label: const Text('SIGN OUT'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: GameColors.danger,
                                  side: const BorderSide(
                                    color: GameColors.danger,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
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

  Widget _buildStatsGrid(player) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        _buildStatCard(
          icon: Icons.sports_esports,
          label: 'GAMES',
          value: player.gamesPlayed.toString(),
          color: GameColors.neonBlue,
        ),
        _buildStatCard(
          icon: Icons.emoji_events,
          label: 'WINS',
          value: player.wins.toString(),
          color: GameColors.neonGreen,
        ),
        _buildStatCard(
          icon: Icons.star,
          label: 'HIGH SCORE',
          value: player.highScore.toString(),
          color: GameColors.superFruit,
        ),
        _buildStatCard(
          icon: Icons.percent,
          label: 'WIN RATE',
          value: '${player.winRate.toStringAsFixed(1)}%',
          color: GameColors.neonPink,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GameColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: GameColors.textSecondary,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

