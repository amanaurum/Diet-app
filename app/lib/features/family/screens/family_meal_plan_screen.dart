import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_card.dart';
import '../models/family_member.dart';
import '../providers/family_provider.dart';

// ── Data models ────────────────────────────────────────────────────────────────

class _MealItem {
  final String emoji;
  final String name;

  /// Base calories per single adult serving.
  final int baseKcal;

  /// Base weight / volume description (e.g. '1 katori', '2 rotis').
  final String baseServing;

  /// Base protein in grams.
  final double baseProteinG;

  const _MealItem(
    this.emoji,
    this.name,
    this.baseKcal,
    this.baseServing, [
    this.baseProteinG = 4.0,
  ]);
}

class _MealSlot {
  final String icon;
  final String label;
  final String time;
  final List<_MealItem> items;

  const _MealSlot(this.icon, this.label, this.time, this.items);

  int get baseKcal => items.fold(0, (s, i) => s + i.baseKcal);
}

// ── 5-meal family plan (base = 1 adult serving) ───────────────────────────────

const List<_MealSlot> _familyMealPlan = [
  _MealSlot('☀️', 'Breakfast', '7–9 AM', [
    _MealItem('🫓', 'Paratha (whole wheat)', 210, '1 piece', 5.0),
    _MealItem('🥛', 'Curd', 60, '1 katori', 4.0),
    _MealItem('☕', 'Chai with milk', 60, '1 cup', 2.0),
  ]),
  _MealSlot('🍎', 'Mid Morning', '10–11 AM', [
    _MealItem('🍌', 'Banana', 90, '1 medium', 1.1),
    _MealItem('🥜', 'Almonds', 70, '10 pieces', 2.5),
  ]),
  _MealSlot('🍱', 'Lunch', '12:30–2 PM', [
    _MealItem('🫓', 'Roti (whole wheat)', 160, '2 pieces', 4.8),
    _MealItem('🍲', 'Dal Tadka', 120, '1 katori', 8.0),
    _MealItem('🥬', 'Aloo Gobi', 145, '1 katori', 3.5),
    _MealItem('🥛', 'Curd', 60, '1 katori', 4.0),
    _MealItem('🥗', 'Kachumber Salad', 30, '1 bowl', 1.0),
  ]),
  _MealSlot('☕', 'Evening Snack', '4–5 PM', [
    _MealItem('☕', 'Masala Chai', 60, '1 cup', 2.0),
    _MealItem('🌾', 'Makhana', 100, '1 handful (30 g)', 3.0),
  ]),
  _MealSlot('🌙', 'Dinner', '7–9 PM', [
    _MealItem('🫓', 'Roti (whole wheat)', 160, '2 pieces', 4.8),
    _MealItem('🫘', 'Rajma', 180, '1 katori', 9.0),
    _MealItem('🥬', 'Jeera Aloo', 130, '1 katori', 2.5),
    _MealItem('🥗', 'Mixed Salad', 30, '1 bowl', 1.0),
  ]),
];

// ── Provider: derived grocery list ────────────────────────────────────────────

/// Returns the scaled grocery list as name→scaled-qty strings.
List<Map<String, String>> _buildGroceryList(
    List<_MealSlot> slots, double scaleFactor) {
  final items = <Map<String, String>>[];
  for (final slot in slots) {
    for (final item in slot.items) {
      items.add({
        'emoji': item.emoji,
        'name': item.name,
        'qty': _scaleServing(item.baseServing, scaleFactor),
      });
    }
  }
  return items;
}

/// Scales a serving string by [factor] — supports simple numeric prefixes.
/// E.g. '2 pieces' × 3 → '6 pieces'.
String _scaleServing(String base, double factor) {
  final match = RegExp(r'^(\d+(?:\.\d+)?)(.*)').firstMatch(base.trim());
  if (match == null) return base;
  final num = double.parse(match.group(1)!);
  final suffix = match.group(2)!;
  final scaled = num * factor;
  final display = scaled == scaled.truncateToDouble()
      ? scaled.toInt().toString()
      : scaled.toStringAsFixed(1);
  return '$display$suffix';
}

// ── Screen ─────────────────────────────────────────────────────────────────────

class FamilyMealPlanScreen extends ConsumerStatefulWidget {
  const FamilyMealPlanScreen({super.key});

  @override
  ConsumerState<FamilyMealPlanScreen> createState() =>
      _FamilyMealPlanScreenState();
}

class _FamilyMealPlanScreenState extends ConsumerState<FamilyMealPlanScreen> {
  bool _groceryExpanded = false;

  Future<void> _copyGroceryList(
      List<Map<String, String>> items, int memberCount) async {
    final sb = StringBuffer();
    sb.writeln('Grocery list for $memberCount people (1 day)');
    sb.writeln('─' * 36);
    for (final item in items) {
      sb.writeln('${item['emoji']} ${item['name']}: ${item['qty']}');
    }
    await Clipboard.setData(ClipboardData(text: sb.toString()));
    if (mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Grocery list copied to clipboard',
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

  Future<void> _shareGroceryList(
      List<Map<String, String>> items, int memberCount) async {
    // Build text and trigger platform share sheet via Share.share if
    // share_plus is available; fall back to clipboard copy.
    final sb = StringBuffer();
    sb.writeln('Grocery list for $memberCount people (1 day) — Thali app');
    sb.writeln();
    for (final item in items) {
      sb.writeln('${item['emoji']} ${item['name']}: ${item['qty']}');
    }
    await Clipboard.setData(ClipboardData(text: sb.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'List copied — paste anywhere to share',
            style: AppTypography.bodyMd.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.leaf500,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral50,
      body: SafeArea(
        child: membersAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.saffron500,
              strokeWidth: 2.5,
            ),
          ),
          error: (e, _) => Center(
            child: Text(
              'Error: $e',
              style: AppTypography.bodyMd.copyWith(color: AppColors.error500),
            ),
          ),
          data: (members) => _buildBody(context, members),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<FamilyMember> members) {
    if (members.isEmpty) {
      return _NoMembersPlaceholder(
        onBack: () => Navigator.of(context).pop(),
      );
    }

    final count = members.length;
    // Scale factor: treat each member as contributing proportionally.
    // We use a simple linear scale where 1 adult = 1.0.
    // Children are weighted at 0.6, teens at 0.85, seniors at 0.85.
    final scaleFactor = members.fold<double>(0.0, (sum, m) {
      return sum +
          switch (m.ageGroup) {
            AgeGroup.child  => 0.60,
            AgeGroup.teen   => 0.85,
            AgeGroup.adult  => 1.00,
            AgeGroup.senior => 0.85,
          };
    });

    final totalCalories = members.fold(0, (s, m) => s + m.estimatedCalories);
    final groceryItems = _buildGroceryList(_familyMealPlan, scaleFactor);

    return CustomScrollView(
      slivers: [
        // ── App bar ──────────────────────────────────────────────────────────
        SliverAppBar(
          pinned: true,
          expandedHeight: 130,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: AppColors.neutral700,
            onPressed: () => Navigator.of(context).pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            titlePadding:
                const EdgeInsets.fromLTRB(20, 0, 20, 16),
            title: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Family Meal Plan',
                  style: AppTypography.headingMd,
                ),
                Text(
                  '$count ${count == 1 ? 'member' : 'members'} · $totalCalories kcal total',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                ),
              ],
            ),
          ),
        ),

        // ── Per-person calorie cards (horizontal scroll) ──────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 10),
                  child: Text(
                    'Per-person calorie needs',
                    style: AppTypography.labelLg,
                  ),
                ),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 16),
                    itemCount: members.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => _CalorieCard(member: members[i]),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Section title ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
            child: Row(
              children: [
                Text("Today's Meal Plan", style: AppTypography.headingMd),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.saffron100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Serves $count',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.saffron600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Meal cards ────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: _familyMealPlan.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _FamilyMealCard(
              slot: _familyMealPlan[i],
              scaleFactor: scaleFactor,
              memberCount: count,
              members: members,
            ),
          ),
        ),

        // ── Grocery list card ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: _GroceryListCard(
              items: groceryItems,
              memberCount: count,
              isExpanded: _groceryExpanded,
              onToggle: () =>
                  setState(() => _groceryExpanded = !_groceryExpanded),
              onCopy: () => _copyGroceryList(groceryItems, count),
              onShare: () => _shareGroceryList(groceryItems, count),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

// ── Per-person calorie mini card ───────────────────────────────────────────────

class _CalorieCard extends StatelessWidget {
  final FamilyMember member;
  const _CalorieCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(member.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 4),
          Text(
            member.firstName,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.neutral700,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            '${member.estimatedCalories} kcal',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.saffron600,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Family Meal Card ───────────────────────────────────────────────────────────

class _FamilyMealCard extends StatefulWidget {
  final _MealSlot slot;
  final double scaleFactor;
  final int memberCount;
  final List<FamilyMember> members;

  const _FamilyMealCard({
    required this.slot,
    required this.scaleFactor,
    required this.memberCount,
    required this.members,
  });

  @override
  State<_FamilyMealCard> createState() => _FamilyMealCardState();
}

class _FamilyMealCardState extends State<_FamilyMealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final scale = widget.scaleFactor;
    final scaledKcal = (slot.baseKcal * scale).round();
    final perPersonKcal = slot.baseKcal;

    return ThaliCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header row — always visible
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _expanded = !_expanded);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.saffron50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child:
                          Text(slot.icon, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(slot.label, style: AppTypography.labelLg.copyWith(color: AppColors.neutral900)),
                        Text(
                          slot.time,
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.neutral500),
                        ),
                      ],
                    ),
                  ),
                  // Calorie totals
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$scaledKcal kcal',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.saffron600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'for ${widget.memberCount}',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.neutral500),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.neutral400,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expandable section
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            child: _expanded
                ? Column(
                    children: [
                      const Divider(height: 1, color: AppColors.neutral100),
                      // Per-person note
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.neutral400,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$perPersonKcal kcal per adult serving',
                              style: AppTypography.bodySm
                                  .copyWith(color: AppColors.neutral500),
                            ),
                          ],
                        ),
                      ),
                      // Food items
                      ...slot.items.map((item) => _FoodItemRow(
                            item: item,
                            scaleFactor: scale,
                          )),
                      // Per-person breakdown
                      Padding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 8, 16, 14),
                        child: _PerPersonBreakdown(
                          members: widget.members,
                          mealKcal: slot.baseKcal,
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _FoodItemRow extends StatelessWidget {
  final _MealItem item;
  final double scaleFactor;

  const _FoodItemRow({required this.item, required this.scaleFactor});

  @override
  Widget build(BuildContext context) {
    final scaledServing = _scaleServing(item.baseServing, scaleFactor);
    final scaledKcal = (item.baseKcal * scaleFactor).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style:
                      AppTypography.bodyMd.copyWith(color: AppColors.neutral800),
                ),
                Text(
                  scaledServing,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.neutral500),
                ),
              ],
            ),
          ),
          Text(
            '$scaledKcal kcal',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.saffron600,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PerPersonBreakdown extends StatelessWidget {
  final List<FamilyMember> members;

  /// Base calories for this meal slot (1 adult serving).
  final int mealKcal;

  const _PerPersonBreakdown({
    required this.members,
    required this.mealKcal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Per person',
            style: AppTypography.labelSm
                .copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: members.map((m) {
              final weight = switch (m.ageGroup) {
                AgeGroup.child  => 0.60,
                AgeGroup.teen   => 0.85,
                AgeGroup.adult  => 1.00,
                AgeGroup.senior => 0.85,
              };
              final portion = (mealKcal * weight).round();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(m.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    '${m.firstName}: $portion kcal',
                    style: AppTypography.labelSm
                        .copyWith(color: AppColors.neutral700),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Grocery List Card ──────────────────────────────────────────────────────────

class _GroceryListCard extends StatelessWidget {
  final List<Map<String, String>> items;
  final int memberCount;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  const _GroceryListCard({
    required this.items,
    required this.memberCount,
    required this.isExpanded,
    required this.onToggle,
    required this.onCopy,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return ThaliCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onToggle();
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.leaf100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('🛒', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Grocery List',
                          style: AppTypography.labelLg
                              .copyWith(color: AppColors.neutral900),
                        ),
                        Text(
                          'For $memberCount people · ${items.length} items',
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.neutral500),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.neutral400,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expandable items list
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            child: isExpanded
                ? Column(
                    children: [
                      const Divider(height: 1, color: AppColors.neutral100),
                      ...items.map((item) => _GroceryItemRow(item: item)),
                      const Divider(height: 1, color: AppColors.neutral100),
                      // Action buttons
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.copy_rounded,
                                label: 'Copy List',
                                color: AppColors.info500,
                                bg: AppColors.info100,
                                onTap: onCopy,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                icon: Icons.share_rounded,
                                label: 'Share',
                                color: AppColors.leaf600,
                                bg: AppColors.leaf100,
                                onTap: onShare,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _GroceryItemRow extends StatelessWidget {
  final Map<String, String> item;
  const _GroceryItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Text(item['emoji'] ?? '•', style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item['name'] ?? '',
              style: AppTypography.bodyMd.copyWith(color: AppColors.neutral800),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.saffron50,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.saffron200),
            ),
            child: Text(
              item['qty'] ?? '',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.saffron600,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── No-members placeholder ─────────────────────────────────────────────────────

class _NoMembersPlaceholder extends StatelessWidget {
  final VoidCallback onBack;
  const _NoMembersPlaceholder({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('👨‍👩‍👧‍👦', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              'No family members yet',
              style: AppTypography.headingMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add family members first to generate a family meal plan.',
              style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onBack,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.saffronGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Go Back',
                  style: AppTypography.labelLg.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
