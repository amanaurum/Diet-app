import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../../shared/widgets/thali_card.dart';
import '../../../core/router/app_router.dart';
import '../models/family_member.dart';
import '../providers/family_provider.dart';

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _switchTo(FamilyMember? member) async {
    HapticFeedback.mediumImpact();
    await ref.read(familyActionsProvider).setActiveMember(member);
    if (mounted) {
      final name = member == null ? 'yourself' : member.firstName;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            member == null
                ? 'Tracking for yourself'
                : 'Now tracking for ${member.emoji} $name',
            style: AppTypography.bodyMd.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.saffron500,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showMemberOptions(FamilyMember member) async {
    HapticFeedback.lightImpact();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _MemberOptionsSheet(
        member: member,
        onEdit: () {
          Navigator.of(context).pop();
          context.push(AppRoutes.familyAddMember, extra: member);
        },
        onDelete: () async {
          Navigator.of(context).pop();
          await _confirmDelete(member);
        },
        onSwitch: () {
          Navigator.of(context).pop();
          _switchTo(member);
        },
      ),
    );
  }

  Future<void> _confirmDelete(FamilyMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove ${member.firstName}?',
          style: AppTypography.headingMd,
        ),
        content: Text(
          'This will permanently delete ${member.firstName}\'s profile and all associated data.',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: AppTypography.labelMd.copyWith(color: AppColors.neutral500)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Remove', style: AppTypography.labelMd.copyWith(color: AppColors.error500)),
          ),
        ],
      ),
    );
    if (confirmed == true && member.id != null) {
      await ref.read(familyActionsProvider).deleteMember(member.id!);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider);
    final activeMember = ref.watch(activeFamilyMemberProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral50,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              onAddTap: () => context.push(AppRoutes.familyAddMember),
            ),
            Expanded(
              child: membersAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.saffron500,
                    strokeWidth: 2.5,
                  ),
                ),
                error: (e, _) => _ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(familyMembersProvider),
                ),
                data: (members) => _buildContent(members, activeMember),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(List<FamilyMember> members, FamilyMember? activeMember) {
    return RefreshIndicator(
      color: AppColors.saffron500,
      onRefresh: () async => ref.invalidate(familyMembersProvider),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Active member tracking card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _ActiveTrackingCard(
                activeMember: activeMember,
                onSwitchToSelf: () => _switchTo(null),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Members grid or empty state
          if (members.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _EmptyState(
                  onAddTap: () => context.push(AppRoutes.familyAddMember),
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Family Members',
                  style: AppTypography.headingMd,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.88,
                children: members.map((m) {
                  return _MemberCard(
                    member: m,
                    isActive: activeMember?.id == m.id,
                    onTap: () => _switchTo(m),
                    onLongPress: () => _showMemberOptions(m),
                  );
                }).toList(),
              ),
            ),
            // Cook For Family card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: _CookForFamilyCard(
                  members: members,
                  onMealPlanTap: () => context.push(AppRoutes.familyMealPlan),
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final VoidCallback onAddTap;
  const _Header({required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Family', style: AppTypography.displayLg),
                const SizedBox(height: 2),
                Text(
                  'Track nutrition for your whole family',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onAddTap();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: AppColors.saffronGradient,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33F4880A),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    'Add Member',
                    style: AppTypography.labelMd.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Active Tracking Card ───────────────────────────────────────────────────────

class _ActiveTrackingCard extends StatelessWidget {
  final FamilyMember? activeMember;
  final VoidCallback onSwitchToSelf;

  const _ActiveTrackingCard({
    required this.activeMember,
    required this.onSwitchToSelf,
  });

  @override
  Widget build(BuildContext context) {
    final trackingName = activeMember == null
        ? 'Yourself'
        : '${activeMember!.emoji} ${activeMember!.firstName}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.saffronGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33F4880A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                activeMember == null ? '🧑' : activeMember!.emoji,
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tracking for',
                  style: AppTypography.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  trackingName,
                  style: AppTypography.headingMd.copyWith(color: Colors.white),
                ),
                if (activeMember != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${activeMember!.estimatedCalories} kcal/day target',
                    style: AppTypography.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (activeMember != null)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onSwitchToSelf();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Switch to me',
                  style: AppTypography.labelSm.copyWith(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Member Card ────────────────────────────────────────────────────────────────

class _MemberCard extends StatelessWidget {
  final FamilyMember member;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _MemberCard({
    required this.member,
    required this.isActive,
    required this.onTap,
    required this.onLongPress,
  });

  Color get _ageGroupColor => switch (member.ageGroup) {
    AgeGroup.child  => AppColors.leaf500,
    AgeGroup.teen   => AppColors.info500,
    AgeGroup.adult  => AppColors.saffron500,
    AgeGroup.senior => AppColors.turmeric500,
  };

  Color get _ageGroupBg => switch (member.ageGroup) {
    AgeGroup.child  => AppColors.leaf100,
    AgeGroup.teen   => AppColors.info100,
    AgeGroup.adult  => AppColors.saffron100,
    AgeGroup.senior => AppColors.turmeric100,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.saffron500 : AppColors.neutral100,
            width: isActive ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isActive
                  ? AppColors.saffron500.withValues(alpha: 0.15)
                  : const Color(0x0A000000),
              blurRadius: isActive ? 12 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: emoji + active badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.emoji, style: const TextStyle(fontSize: 48)),
                const Spacer(),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.saffron500,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Active',
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              member.firstName,
              style: AppTypography.labelLg.copyWith(color: AppColors.neutral900),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              member.relation.label,
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
            ),
            const SizedBox(height: 8),
            // Age group badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _ageGroupBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                member.ageGroup.shortLabel,
                style: AppTypography.labelSm.copyWith(
                  color: _ageGroupColor,
                  fontSize: 10,
                ),
              ),
            ),
            const Spacer(),
            // Calorie target
            Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 4),
                Text(
                  '${member.estimatedCalories} kcal',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.neutral700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAddTap;
  const _EmptyState({required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return ThaliCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Text('👨‍👩‍👧‍👦', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'Track nutrition for\nyour whole family',
            style: AppTypography.headingMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your spouse, parents, or children. Adjust today\'s meal plan to serve everyone\'s needs.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ThaliButton(
            label: 'Add Family Member',
            onTap: onAddTap,
            isFullWidth: false,
            leadingIcon: const Icon(Icons.person_add_rounded, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}

// ── Cook For Family Card ───────────────────────────────────────────────────────

class _CookForFamilyCard extends StatelessWidget {
  final List<FamilyMember> members;
  final VoidCallback onMealPlanTap;

  const _CookForFamilyCard({
    required this.members,
    required this.onMealPlanTap,
  });

  int get _totalCalories =>
      members.fold(0, (sum, m) => sum + m.estimatedCalories);

  @override
  Widget build(BuildContext context) {
    return ThaliCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('👨‍🍳', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cook for ${members.length} ${members.length == 1 ? 'person' : 'people'} today',
                      style: AppTypography.headingMd,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total daily need: $_totalCalories kcal',
                      style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Per-person mini calorie chips (horizontal scroll)
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: members.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final m = members[i];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.saffron50,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.saffron200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(m.emoji, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 5),
                      Text(
                        '${m.estimatedCalories} kcal',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.saffron600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ThaliButton(
                  label: 'Family Meal Plan',
                  onTap: onMealPlanTap,
                  leadingIcon: const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Member Options Bottom Sheet ────────────────────────────────────────────────

class _MemberOptionsSheet extends StatelessWidget {
  final FamilyMember member;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSwitch;

  const _MemberOptionsSheet({
    required this.member,
    required this.onEdit,
    required this.onDelete,
    required this.onSwitch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.neutral200,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Member info
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Text(member.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.firstName, style: AppTypography.headingMd),
                    Text(
                      '${member.relation.label} · ${member.ageGroup.shortLabel}',
                      style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.neutral100),
          // Actions
          _OptionTile(
            icon: Icons.swap_horiz_rounded,
            color: AppColors.saffron500,
            label: 'Track for ${member.firstName}',
            onTap: onSwitch,
          ),
          _OptionTile(
            icon: Icons.edit_rounded,
            color: AppColors.info500,
            label: 'Edit Profile',
            onTap: onEdit,
          ),
          _OptionTile(
            icon: Icons.delete_outline_rounded,
            color: AppColors.error500,
            label: 'Remove from Family',
            onTap: onDelete,
            isDestructive: true,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ThaliButton(
              label: 'Cancel',
              variant: ThaliButtonVariant.ghost,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _OptionTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        label,
        style: AppTypography.labelMd.copyWith(
          color: isDestructive ? AppColors.error500 : AppColors.neutral900,
        ),
      ),
    );
  }
}

// ── Error State ────────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😕', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              'Could not load family',
              style: AppTypography.headingMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ThaliButton(
              label: 'Retry',
              onTap: onRetry,
              isFullWidth: false,
              variant: ThaliButtonVariant.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
