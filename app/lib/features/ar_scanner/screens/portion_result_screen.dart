import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import 'portion_scanner_screen.dart';

/// Standalone full-screen result view — alternative to the bottom-sheet pattern
/// in PortionScannerScreen. Pass via GoRouter extra map.
///
/// Usage:
/// ```dart
/// context.push(AppRoutes.portionResult, extra: {
///   'result': portionScanResult,
///   'meal_type': 'lunch',
///   'image_bytes': uint8ListOrNull,
/// });
/// ```
class PortionResultScreen extends StatefulWidget {
  final PortionScanResult result;
  final String mealType;
  final Uint8List? capturedImageBytes;

  const PortionResultScreen({
    super.key,
    required this.result,
    required this.mealType,
    this.capturedImageBytes,
  });

  @override
  State<PortionResultScreen> createState() => _PortionResultScreenState();
}

class _PortionResultScreenState extends State<PortionResultScreen> {
  double _weightMultiplier = 1.0;

  double get _adjustedWeight => widget.result.estimatedWeightG * _weightMultiplier;
  double get _adjustedCalories => widget.result.calories * _weightMultiplier;
  double get _adjustedProtein => widget.result.proteinG * _weightMultiplier;
  double get _adjustedCarbs => widget.result.carbsG * _weightMultiplier;
  double get _adjustedFat => widget.result.fatG * _weightMultiplier;
  double get _adjustedFiber => widget.result.fiberG * _weightMultiplier;

  Color _confidenceColor(double confidence) {
    if (confidence >= 0.75) return AppColors.leaf500;
    if (confidence >= 0.5) return AppColors.warning500;
    return AppColors.error500;
  }

  String _confidenceLabel(double confidence) {
    if (confidence >= 0.75) return 'High confidence';
    if (confidence >= 0.5) return 'Medium confidence';
    return 'Low confidence — verify manually';
  }

  void _useResult() {
    HapticFeedback.mediumImpact();
    // Pop back to scanner, then navigate to food search.
    // The caller can also intercept this via Navigator result.
    context.pop();
    context.push(AppRoutes.foodSearch, extra: widget.mealType);
  }

  void _tryAgain() {
    HapticFeedback.lightImpact();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final confidenceColor = _confidenceColor(result.confidence);
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Scrollable content
          CustomScrollView(
            slivers: [
              // Hero app bar with captured image
              SliverAppBar(
                expandedHeight: widget.capturedImageBytes != null ? 240 : 120,
                pinned: true,
                backgroundColor: Colors.white,
                elevation: 0,
                leading: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.pop();
                  },
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Portion Result',
                    style: AppTypography.headingMd.copyWith(
                      color: Colors.white,
                      shadows: [
                        const Shadow(color: Colors.black54, blurRadius: 6),
                      ],
                    ),
                  ),
                  background: widget.capturedImageBytes != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              widget.capturedImageBytes!,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black54],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          decoration: const BoxDecoration(
                            gradient: AppColors.saffronGradient,
                          ),
                          child: const Center(
                            child: Text('\u{1F37D}\uFE0F', style: TextStyle(fontSize: 60)),
                          ),
                        ),
                ),
              ),

              SliverPadding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPad + 120),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Food name
                    _SectionHeader(label: 'Identified food'),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(result.foodName, style: AppTypography.headingXL),
                              if (result.alternatives.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  children: result.alternatives.map((alt) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.neutral50,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: AppColors.neutral200),
                                      ),
                                      child: Text(
                                        alt,
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.neutral600,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text('\u{1F35B}', style: TextStyle(fontSize: 40)),
                      ],
                    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0, duration: 350.ms),

                    const SizedBox(height: 28),

                    // Estimated weight
                    _SectionHeader(label: 'Estimated weight'),
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: AppColors.saffronGradient,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.saffron500.withValues(alpha: 0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '~${_adjustedWeight.toStringAsFixed(0)}',
                              style: AppTypography.numericXL.copyWith(
                                color: Colors.white,
                                fontSize: 52,
                                letterSpacing: -2,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8, left: 6),
                              child: Text(
                                'g',
                                style: AppTypography.headingXL.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 100.ms)
                          .scale(
                            begin: const Offset(0.8, 0.8),
                            end: const Offset(1.0, 1.0),
                            duration: 500.ms,
                            delay: 100.ms,
                            curve: Curves.elasticOut,
                          ),
                    ),

                    const SizedBox(height: 24),

                    // Confidence
                    _SectionHeader(label: 'Confidence'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: confidenceColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: confidenceColor.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _confidenceLabel(result.confidence),
                                style: AppTypography.labelMd.copyWith(color: confidenceColor),
                              ),
                              Text(
                                '${(result.confidence * 100).toStringAsFixed(0)}%',
                                style: AppTypography.numericMd.copyWith(
                                  color: confidenceColor,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: result.confidence,
                              backgroundColor: AppColors.neutral100,
                              valueColor: AlwaysStoppedAnimation<Color>(confidenceColor),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 150.ms),

                    const SizedBox(height: 20),

                    // Reasoning
                    if (result.reasoning.isNotEmpty) ...[
                      _SectionHeader(label: 'How it was calculated'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.neutral50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.neutral100),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('\u{1F9EE}', style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                result.reasoning,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.neutral600,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                      const SizedBox(height: 20),
                    ],

                    // Macro breakdown
                    _SectionHeader(label: 'Estimated nutrition for ${_adjustedWeight.toStringAsFixed(0)}g'),
                    const SizedBox(height: 12),
                    _MacroBreakdownCard(
                      calories: _adjustedCalories,
                      protein: _adjustedProtein,
                      carbs: _adjustedCarbs,
                      fat: _adjustedFat,
                      fiber: _adjustedFiber,
                    ).animate().fadeIn(duration: 400.ms, delay: 250.ms),

                    const SizedBox(height: 24),

                    // Weight slider
                    _SectionHeader(label: 'Adjust weight'),
                    const SizedBox(height: 8),
                    Text(
                      'Fine-tune the estimate if it looks slightly off',
                      style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      decoration: BoxDecoration(
                        color: AppColors.saffron50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.saffron100),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Current weight',
                                style: AppTypography.labelMd.copyWith(color: AppColors.neutral600),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.saffron500,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${_adjustedWeight.toStringAsFixed(0)}g',
                                  style: AppTypography.labelMd.copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppColors.saffron500,
                              inactiveTrackColor: AppColors.neutral100,
                              thumbColor: AppColors.saffron500,
                              overlayColor: AppColors.saffron500.withValues(alpha: 0.15),
                              trackHeight: 4,
                            ),
                            child: Slider(
                              value: _weightMultiplier,
                              min: 0.5,
                              max: 1.5,
                              divisions: 20,
                              onChanged: (v) {
                                HapticFeedback.selectionClick();
                                setState(() => _weightMultiplier = v);
                              },
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '-50% (${(widget.result.estimatedWeightG * 0.5).toStringAsFixed(0)}g)',
                                style: AppTypography.labelSm.copyWith(color: AppColors.neutral400),
                              ),
                              Text(
                                '+50% (${(widget.result.estimatedWeightG * 1.5).toStringAsFixed(0)}g)',
                                style: AppTypography.labelSm.copyWith(color: AppColors.neutral400),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

                    const SizedBox(height: 8),
                  ]),
                ),
              ),
            ],
          ),

          // Fixed bottom action bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(24, 16, 24, bottomPad + 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ThaliButton(
                      label: '\u21BA Try again',
                      variant: ThaliButtonVariant.secondary,
                      onTap: _tryAgain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ThaliButton(
                      label: '\u2713 Use ${_adjustedWeight.toStringAsFixed(0)}g',
                      onTap: _useResult,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0, duration: 300.ms),
          ),
        ],
      ),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: AppTypography.labelSm.copyWith(
        color: AppColors.neutral400,
        letterSpacing: 0.8,
        fontSize: 10,
      ),
    );
  }
}

// ── Macro breakdown card ──────────────────────────────────────────────────────

class _MacroBreakdownCard extends StatelessWidget {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  const _MacroBreakdownCard({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.saffron50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.saffron100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MacroItem(
            label: 'kcal',
            value: calories.toStringAsFixed(0),
            color: AppColors.saffron500,
            bg: AppColors.saffron100,
            icon: '\u{1F525}',
          ),
          _MacroItem(
            label: 'protein',
            value: '${protein.toStringAsFixed(1)}g',
            color: AppColors.leaf500,
            bg: AppColors.leaf100,
            icon: '\u{1F4AA}',
          ),
          _MacroItem(
            label: 'carbs',
            value: '${carbs.toStringAsFixed(1)}g',
            color: AppColors.info500,
            bg: AppColors.info100,
            icon: '\u{1F35E}',
          ),
          _MacroItem(
            label: 'fat',
            value: '${fat.toStringAsFixed(1)}g',
            color: AppColors.turmeric500,
            bg: AppColors.turmeric100,
            icon: '\u{1F9C8}',
          ),
          _MacroItem(
            label: 'fiber',
            value: '${fiber.toStringAsFixed(1)}g',
            color: const Color(0xFF7C3AED),
            bg: const Color(0xFFF5F3FF),
            icon: '\u{1F33F}',
          ),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;
  final String icon;

  const _MacroItem({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.numericMd.copyWith(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: color.withValues(alpha: 0.7),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
