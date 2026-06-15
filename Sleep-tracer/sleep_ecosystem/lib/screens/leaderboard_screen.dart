import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/community_provider.dart';
import '../widgets/glass_card.dart';

/// Screen 10: Community Leaderboard — peer ranking, active challenge banner, group averages.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final commProv = context.watch<CommunityProvider>();
    final leaderboard = commProv.leaderboard;
    final userRank = commProv.userRank;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Community Circle', style: AppTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Compare optimization scores and cheer friends',
                  style: AppTheme.bodyMedium),
              const SizedBox(height: 20),

              // ─── ACTIVE CHALLENGE BANNER ───────────────────────
              GlassCard(
                glowColor: AppTheme.amber,
                borderLeftColor: AppTheme.amber,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ACTIVE GROUP CHALLENGE',
                            style: AppTheme.labelBold
                                .copyWith(color: AppTheme.amber)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.amber.withOpacity(0.12),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: Text('3 days left',
                              style: AppTheme.labelBold
                                  .copyWith(fontSize: 10, color: AppTheme.amber)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('Consistent Circadian Sync',
                        style: AppTheme.titleMedium
                            .copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Maintain sleep score > 85 for 7 consecutive days.',
                        style: AppTheme.bodySmall),
                    const SizedBox(height: 14),

                    // Challenge Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.65,
                        backgroundColor: AppTheme.cardDark,
                        valueColor: AlwaysStoppedAnimation(AppTheme.amber),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Group progress: 65%', style: AppTheme.bodySmall),
                        Text('Goal: 100%',
                            style: AppTheme.bodySmall
                                .copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── BENTO STATS GRID ──────────────────────────────
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  _buildStatTile('Active Friends', '14 peers', Icons.people_rounded,
                      AppTheme.royalBlue),
                  _buildStatTile('Group Avg Score', '84.6%',
                      Icons.star_rounded, AppTheme.success),
                ],
              ),
              const SizedBox(height: 24),

              // ─── LEADERBOARD LIST ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('LEADERBOARD STANDINGS', style: AppTheme.labelBold),
                  Text(
                    'Your Rank: #$userRank',
                    style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.brightCyan, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: leaderboard.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final peer = leaderboard[index];
                  final isSelf = peer.isCurrentUser;

                  return GlassCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    glowColor: isSelf ? AppTheme.royalBlue : null,
                    child: Row(
                      children: [
                        // Rank position index
                        Container(
                          width: 28,
                          alignment: Alignment.center,
                          child: _buildRankBadge(peer.rank),
                        ),
                        const SizedBox(width: 12),

                        // Avatar
                        CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              _getAvatarBg(peer.rank, isSelf),
                          child: Text(
                            peer.name[0],
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isSelf ? Colors.white : AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Name and Streak
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                peer.name + (isSelf ? ' (You)' : ''),
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: isSelf
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelf
                                      ? AppTheme.brightCyan
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 14,
                                    color: AppTheme.amber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${peer.streak} day streak',
                                    style: AppTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Score
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${peer.sleepScore}',
                              style: AppTheme.metricValue.copyWith(
                                fontSize: 20,
                                color: _getScoreColor(peer.sleepScore),
                              ),
                            ),
                            Text('Sleep Score', style: AppTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(
      String title, String value, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: AppTheme.bodySmall),
                Text(value,
                    style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    if (rank == 1) {
      return const Icon(Icons.emoji_events_rounded, color: AppTheme.amber, size: 22);
    } else if (rank == 2) {
      return const Icon(Icons.emoji_events_rounded, color: Color(0xFFC0C0C0), size: 20); // Silver
    } else if (rank == 3) {
      return const Icon(Icons.emoji_events_rounded, color: Color(0xFFCD7F32), size: 18); // Bronze
    }
    return Text(
      '#$rank',
      style: AppTheme.bodySmall
          .copyWith(fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
    );
  }

  Color _getAvatarBg(int rank, bool isSelf) {
    if (isSelf) return AppTheme.royalBlue;
    switch (rank) {
      case 1:
        return AppTheme.amber.withOpacity(0.2);
      case 2:
        return const Color(0xFFC0C0C0).withOpacity(0.2);
      case 3:
        return const Color(0xFFCD7F32).withOpacity(0.2);
      default:
        return AppTheme.cardDark;
    }
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return AppTheme.success;
    if (score >= 80) return AppTheme.brightCyan;
    if (score >= 70) return AppTheme.warning;
    return AppTheme.danger;
  }
}
