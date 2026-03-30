import 'package:flutter/material.dart';
import '../../../shared/models/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Profile', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: profileAsync.when(
        data: (profile) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Avatar + name
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.saffron100,
                    child: Text(
                      profile?.firstName.substring(0, 1).toUpperCase() ?? '?',
                      style: AppTypography.displayLg.copyWith(color: AppColors.saffron500),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(profile?.fullName ?? '--', style: AppTypography.headingLg),
                  Text(
                    profile?.phone ?? profile?.email ?? '',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Info tiles
            _InfoSection(title: 'My Stats', tiles: [
              _InfoTile(icon: '⚖️', label: 'Current Weight', value: '${profile?.currentWeightKg.toStringAsFixed(1) ?? "--"}kg'),
              _InfoTile(icon: '📏', label: 'Height', value: '${profile?.heightCm.toStringAsFixed(0) ?? "--"}cm'),
              _InfoTile(icon: '🎯', label: 'Goal', value: _goalLabel(profile?.goal)),
              _InfoTile(icon: '🔥', label: 'Daily Calories', value: '${profile?.targets?.calories ?? "--"} kcal'),
            ]),
            const SizedBox(height: 20),
            _InfoSection(title: 'Preferences', tiles: [
              _InfoTile(icon: '🍱', label: 'Diet Type', value: _capitalize(profile?.dietPreference ?? '--')),
              _InfoTile(icon: '🗺️', label: 'Region', value: _capitalize(profile?.region ?? '--')),
              _InfoTile(icon: '🏃', label: 'Activity Level', value: _capitalize((profile?.activityLevel ?? '--').replaceAll('_', ' '))),
            ]),
            const SizedBox(height: 20),
            if (profile?.targets != null) ...[
              Text('Daily Targets', style: AppTypography.headingMd),
              const SizedBox(height: 12),
              _MacroTargetsCard(profile: profile!),
              const SizedBox(height: 20),
            ],
            if (profile != null) ...[
              _BmiCard(profile: profile),
              const SizedBox(height: 20),
            ],
            ThaliButton(
              label: 'Sign Out',
              variant: ThaliButtonVariant.destructive,
              onTap: () async {
                await ref.read(authActionsProvider).signOut();
                if (context.mounted) context.go(AppRoutes.login);
              },
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.saffron500)),
        error: (_, __) => Center(child: Text('Could not load profile', style: AppTypography.bodyMd)),
      ),
    );
  }

  String _goalLabel(String? goal) => switch (goal) {
    'lose_weight'  => 'Lose Weight',
    'gain_muscle'  => 'Build Muscle',
    'maintain'     => 'Stay Healthy',
    _              => '--',
  };

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<_InfoTile> tiles;

  const _InfoSection({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.headingMd),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neutral100),
          ),
          child: Column(
            children: tiles.asMap().entries.map((e) {
              final isLast = e.key == tiles.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast) const Divider(height: 1, indent: 50, color: AppColors.neutral100),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: AppTypography.bodyMd.copyWith(color: AppColors.neutral700)),
          ),
          Text(value, style: AppTypography.labelMd.copyWith(color: AppColors.neutral600)),
        ],
      ),
    );
  }
}

// ── Macro Targets Card ────────────────────────────────────────────────────────

class _MacroTargetsCard extends StatelessWidget {
  final UserProfile profile;
  const _MacroTargetsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final t = profile.targets!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.saffron50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.saffron100),
      ),
      child: Column(
        children: [
          // Calorie row
          Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Daily Calories', style: AppTypography.labelMd),
              ),
              Text(
                '${t.calories} kcal',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.saffron600,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.saffron100),
          const SizedBox(height: 12),
          // Macro grid
          Row(
            children: [
              _MacroChip('🥩', 'Protein', '${t.proteinG}g', AppColors.leaf500),
              _MacroChip('🍚', 'Carbs', '${t.carbsG}g', AppColors.info500),
              _MacroChip('🥑', 'Fat', '${t.fatG}g', AppColors.turmeric500),
              _MacroChip('🥦', 'Fiber', '${t.fiberG}g', const Color(0xFF7C3AED)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.saffron100),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('💧', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text('Water goal', style: AppTypography.bodyMd),
              const Spacer(),
              Text(
                '${(t.waterMl / 1000).toStringAsFixed(1)}L  (${t.waterGlasses} glasses)',
                style: AppTypography.labelSm.copyWith(color: AppColors.info500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;
  const _MacroChip(this.emoji, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(value,
              style: AppTypography.labelMd
                  .copyWith(color: color, fontWeight: FontWeight.w700)),
          Text(label,
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
        ],
      ),
    );
  }
}

// ── BMI Card ──────────────────────────────────────────────────────────────────

class _BmiCard extends StatelessWidget {
  final UserProfile profile;
  const _BmiCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;
    final category = profile.bmiCategory;

    // BMI ranges: <18.5 under, 18.5-25 normal, 25-30 overweight, 30+ obese
    final Color bmiColor;
    final String bmiEmoji;
    if (bmi < 18.5) {
      bmiColor = AppColors.info500;
      bmiEmoji = '📉';
    } else if (bmi < 25) {
      bmiColor = AppColors.leaf500;
      bmiEmoji = '✅';
    } else if (bmi < 30) {
      bmiColor = AppColors.warning500;
      bmiEmoji = '⚠️';
    } else {
      bmiColor = AppColors.error500;
      bmiEmoji = '🔴';
    }

    // Scale position: BMI 15-40 → 0-1
    final pos = ((bmi - 15) / 25).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(bmiEmoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('BMI Index', style: AppTypography.headingMd),
              const Spacer(),
              Text(
                bmi.toStringAsFixed(1),
                style: AppTypography.numericLg.copyWith(
                  color: bmiColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            category,
            style: AppTypography.labelMd.copyWith(color: bmiColor),
          ),
          const SizedBox(height: 16),
          // BMI scale bar
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Track with 4 segments
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Row(
                  children: [
                    Expanded(child: Container(height: 10, color: AppColors.info500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 10, color: AppColors.leaf500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 10, color: AppColors.warning500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 10, color: AppColors.error500.withValues(alpha: 0.3))),
                  ],
                ),
              ),
              // Indicator dot
              Positioned(
                left: pos * (MediaQuery.of(context).size.width - 72) - 6,
                top: -3,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: bmiColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: bmiColor.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Labels
          const Row(
            children: [
              Expanded(child: Text('Under', textAlign: TextAlign.center)),
              Expanded(child: Text('Normal', textAlign: TextAlign.center)),
              Expanded(child: Text('Over', textAlign: TextAlign.center)),
              Expanded(child: Text('Obese', textAlign: TextAlign.center)),
            ],
          ),
        ],
      ),
    );
  }
}
