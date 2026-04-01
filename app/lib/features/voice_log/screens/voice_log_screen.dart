import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:dio/dio.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/env.dart';
import '../../../core/router/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../home/providers/home_provider.dart';

// ── Mic state ─────────────────────────────────────────────────────────────────

enum _MicState { idle, listening, processing }

// ── Parse result model ────────────────────────────────────────────────────────

class _ParseResult {
  final bool parsed;
  final String foodName;
  final double quantity;
  final String unit;
  final String? mealType;
  final int calories;
  final double proteinG;
  final double confidence;

  const _ParseResult({
    required this.parsed,
    required this.foodName,
    required this.quantity,
    required this.unit,
    this.mealType,
    required this.calories,
    required this.proteinG,
    required this.confidence,
  });

  factory _ParseResult.fromJson(Map<String, dynamic> j) => _ParseResult(
        parsed: j['parsed'] as bool? ?? false,
        foodName: j['food_name'] as String? ?? '',
        quantity: (j['quantity'] as num?)?.toDouble() ?? 1.0,
        unit: j['unit'] as String? ?? 'serving',
        mealType: j['meal_type'] as String?,
        calories: (j['calories'] as num?)?.round() ?? 0,
        proteinG: (j['protein_g'] as num?)?.toDouble() ?? 0.0,
        confidence: (j['confidence'] as num?)?.toDouble() ?? 0.0,
      );
}

// ── Quick log item ────────────────────────────────────────────────────────────

class _QuickLogItem {
  final String emoji;
  final String label;
  final int calories;
  final String foodName;
  final String mealType;

  const _QuickLogItem({
    required this.emoji,
    required this.label,
    required this.calories,
    required this.foodName,
    required this.mealType,
  });
}

const _quickItems = [
  _QuickLogItem(emoji: '☕', label: 'Chai +1', calories: 35, foodName: 'Chai with milk', mealType: 'snack'),
  _QuickLogItem(emoji: '💧', label: 'Paani +1 glass', calories: 0, foodName: 'Water', mealType: 'other'),
  _QuickLogItem(emoji: '🥜', label: 'Mutthi bhar makhana', calories: 100, foodName: 'Makhana', mealType: 'snack'),
  _QuickLogItem(emoji: '🍌', label: '1 Kela', calories: 90, foodName: 'Banana', mealType: 'snack'),
  _QuickLogItem(emoji: '🥛', label: 'Dahi 1 katori', calories: 60, foodName: 'Curd/Dahi', mealType: 'lunch'),
  _QuickLogItem(emoji: '🍎', label: '1 Fruit', calories: 80, foodName: 'Mixed Fruit', mealType: 'snack'),
];

// ── Placeholder examples ──────────────────────────────────────────────────────

const _placeholders = [
  'aaj maine dal chawal khaya',
  'subah 2 paratha khaya',
  'dinner mein biryani tha',
  '3 baje chai pi',
  'poha half plate',
];

// ── Meal type chips ───────────────────────────────────────────────────────────

const _mealTypes = ['breakfast', 'lunch', 'snack', 'dinner'];

// ── Screen ────────────────────────────────────────────────────────────────────

class VoiceLogScreen extends ConsumerStatefulWidget {
  const VoiceLogScreen({super.key});

  @override
  ConsumerState<VoiceLogScreen> createState() => _VoiceLogScreenState();
}

class _VoiceLogScreenState extends ConsumerState<VoiceLogScreen>
    with TickerProviderStateMixin {
  // Speech
  final _stt = SpeechToText();
  bool _sttAvailable = false;
  _MicState _micState = _MicState.idle;

  // Text input
  final _textCtrl = TextEditingController();
  final _focusNode = FocusNode();

  // Placeholder cycling
  int _placeholderIndex = 0;
  Timer? _placeholderTimer;

  // Ripple animation
  late final AnimationController _rippleCtrl;

  // Result
  _ParseResult? _result;
  String? _selectedMealType;
  bool _isLoggingResult = false;

  @override
  void initState() {
    super.initState();
    _initStt();
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _startPlaceholderTimer();
  }

  @override
  void dispose() {
    _placeholderTimer?.cancel();
    _textCtrl.dispose();
    _focusNode.dispose();
    _rippleCtrl.dispose();
    _stt.cancel();
    super.dispose();
  }

  Future<void> _initStt() async {
    _sttAvailable = await _stt.initialize(
      onError: (error) {
        if (mounted) setState(() => _micState = _MicState.idle);
      },
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          setState(() => _micState = _MicState.idle);
        }
      },
    );
    if (mounted) setState(() {});
  }

  void _startPlaceholderTimer() {
    _placeholderTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        _placeholderIndex = (_placeholderIndex + 1) % _placeholders.length;
      });
    });
  }

  Future<void> _toggleListening() async {
    HapticFeedback.mediumImpact();
    if (_micState == _MicState.listening) {
      await _stt.stop();
      setState(() => _micState = _MicState.idle);
      return;
    }
    if (!_sttAvailable) {
      _showSnackbar('Microphone not available on this device');
      return;
    }
    setState(() {
      _micState = _MicState.listening;
      _result = null;
      _selectedMealType = null;
    });
    await _stt.listen(
      localeId: 'hi_IN',
      onResult: (result) {
        if (!mounted) return;
        if (result.finalResult) {
          final text = result.recognizedWords;
          _textCtrl.text = text;
          setState(() => _micState = _MicState.idle);
          if (text.isNotEmpty) _submitText(text);
        }
      },
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
    // Fallback to English if Hindi fails
    if (!_stt.isListening && mounted) {
      await _stt.listen(
        localeId: 'en_US',
        onResult: (result) {
          if (!mounted) return;
          if (result.finalResult) {
            final text = result.recognizedWords;
            _textCtrl.text = text;
            setState(() => _micState = _MicState.idle);
            if (text.isNotEmpty) _submitText(text);
          }
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );
    }
  }

  Future<void> _submitText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _micState = _MicState.processing;
      _result = null;
    });

    try {
      final dio = Dio();
      final response = await dio.post(
        '${Env.backendUrl}/nlp/parse-food',
        data: {'text': trimmed},
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final parsed = _ParseResult.fromJson(response.data as Map<String, dynamic>);
      setState(() {
        _result = parsed;
        _micState = _MicState.idle;
        _selectedMealType = parsed.mealType;
      });

      if (!parsed.parsed || parsed.confidence < 0.4) {
        _showSnackbar('समझ नहीं आया \u{1F605} Search करके try करें');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) context.push(AppRoutes.foodSearch, extra: 'lunch');
      }
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _micState = _MicState.idle;
      });
      _showSnackbar('Network error: ${e.message ?? 'Please try again'}');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _micState = _MicState.idle;
      });
      _showSnackbar('Something went wrong. Please try again.');
    }
  }

  Future<void> _logResult() async {
    final result = _result;
    if (result == null) return;
    final mealType = _selectedMealType ?? _detectMealType();

    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    setState(() => _isLoggingResult = true);
    HapticFeedback.mediumImpact();
    try {
      final dio = Dio();
      await dio.post(
        '${Env.backendUrl}/nlp/parse-and-log',
        data: {
          'user_id': authUser.id,
          'text': _textCtrl.text,
          'meal_type': mealType,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      ref.invalidate(dailySummaryProvider);
      if (mounted) {
        unawaited(awardXP(ref, 'log_meal', context: context));
        _showSnackbar('\u2705 ${result.foodName} logged!');
        setState(() {
          _result = null;
          _textCtrl.clear();
          _isLoggingResult = false;
        });
      }
    } on DioException {
      if (mounted) {
        setState(() => _isLoggingResult = false);
        _showSnackbar('Failed to log. Try again.');
      }
    }
  }

  Future<void> _logQuickItem(_QuickLogItem item) async {
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;
    HapticFeedback.selectionClick();

    final supabase = ref.read(supabaseProvider);
    await supabase.from('meal_logs').insert({
      'user_id': authUser.id,
      'meal_type': item.mealType,
      'food_name': item.foodName,
      'quantity': 1.0,
      'unit': 'serving',
      'calories': item.calories,
      'protein_g': 0.0,
      'carbs_g': 0.0,
      'fat_g': 0.0,
      'fiber_g': 0.0,
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    });
    ref.invalidate(dailySummaryProvider);
    if (mounted) {
      unawaited(awardXP(ref, 'log_meal', context: context));
      _showSnackbar(
        '\u2705 ${item.emoji} ${item.label.replaceAll('+1', '').trim()} logged!'
        '${item.calories > 0 ? ' (${item.calories} kcal)' : ''}',
      );
    }
  }

  String _detectMealType() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 11) return 'breakfast';
    if (hour >= 11 && hour < 15) return 'lunch';
    if (hour >= 15 && hour < 18) return 'snack';
    return 'dinner';
  }

  void _showSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTypography.bodyMd.copyWith(color: Colors.white)),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Voice Log', style: AppTypography.headingMd),
        centerTitle: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.surface300),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            _MicSection(
              micState: _micState,
              rippleCtrl: _rippleCtrl,
              onTap: _toggleListening,
            ),
            const SizedBox(height: 32),
            _TextInputSection(
              controller: _textCtrl,
              focusNode: _focusNode,
              placeholderIndex: _placeholderIndex,
              isDisabled: _micState == _MicState.listening,
              onSubmit: _submitText,
            ),
            const SizedBox(height: 24),
            _QuickLogSection(onLogItem: _logQuickItem),
            const SizedBox(height: 16),
            if (_result != null) ...[
              _ParseResultCard(
                result: _result!,
                selectedMealType: _selectedMealType,
                isLogging: _isLoggingResult,
                onMealTypeSelected: (mt) => setState(() => _selectedMealType = mt),
                onLog: _logResult,
                onEdit: () {
                  context.push(
                    AppRoutes.foodSearch,
                    extra: _selectedMealType ?? _detectMealType(),
                  );
                },
                onSearch: () => context.push(AppRoutes.foodSearch, extra: _detectMealType()),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.15, end: 0),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Mic Section ───────────────────────────────────────────────────────────────

class _MicSection extends StatelessWidget {
  final _MicState micState;
  final AnimationController rippleCtrl;
  final VoidCallback onTap;

  const _MicSection({
    required this.micState,
    required this.rippleCtrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (micState == _MicState.listening) ...[
                _RippleRing(controller: rippleCtrl, delay: 0.0, size: 140),
                _RippleRing(controller: rippleCtrl, delay: 0.33, size: 160),
                _RippleRing(controller: rippleCtrl, delay: 0.66, size: 180),
              ],
              _MicButton(micState: micState),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            micState == _MicState.idle
                ? 'बोलिए या type करें'
                : micState == _MicState.listening
                    ? 'Listening...'
                    : 'Understanding...',
            key: ValueKey(micState),
            style: AppTypography.bodyMd.copyWith(
              color: micState == _MicState.listening
                  ? AppColors.error500
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  final _MicState micState;
  const _MicButton({required this.micState});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: micState == _MicState.listening
            ? const LinearGradient(
                colors: [Color(0xFFFF4B4B), Color(0xFFCC0000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : AppColors.neonGradient,
        boxShadow: [
          BoxShadow(
            color: (micState == _MicState.listening ? AppColors.error500 : AppColors.neon400)
                .withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: micState == _MicState.processing
          ? const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: AppColors.surface100,
                  strokeWidth: 2.5,
                ),
              ),
            )
          : const Icon(Icons.mic_rounded, color: AppColors.surface100, size: 36),
    );
  }
}

class _RippleRing extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final double size;

  const _RippleRing({
    required this.controller,
    required this.delay,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = ((controller.value + delay) % 1.0);
        final opacity = (1.0 - t).clamp(0.0, 0.5);
        final scale = 0.6 + t * 0.4;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.error500.withValues(alpha: opacity),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Text Input Section ────────────────────────────────────────────────────────

class _TextInputSection extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final int placeholderIndex;
  final bool isDisabled;
  final ValueChanged<String> onSubmit;

  const _TextInputSection({
    required this.controller,
    required this.focusNode,
    required this.placeholderIndex,
    required this.isDisabled,
    required this.onSubmit,
  });

  @override
  State<_TextInputSection> createState() => _TextInputSectionState();
}

class _TextInputSectionState extends State<_TextInputSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface200,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surface400),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: TextField(
                key: const ValueKey('text_input'),
                controller: widget.controller,
                focusNode: widget.focusNode,
                enabled: !widget.isDisabled,
                minLines: 1,
                maxLines: 3,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: _placeholders[widget.placeholderIndex],
                  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textDisabled),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: widget.onSubmit,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              final text = widget.controller.text.trim();
              if (text.isNotEmpty) {
                HapticFeedback.lightImpact();
                widget.onSubmit(text);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.neonGradient,
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: AppColors.surface100, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Quick Log Section ─────────────────────────────────────────────────────────

class _QuickLogSection extends StatelessWidget {
  final Future<void> Function(_QuickLogItem) onLogItem;
  const _QuickLogSection({required this.onLogItem});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick add',
          style: AppTypography.labelMd.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _quickItems.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => _QuickLogChip(
              item: _quickItems[i],
              onTap: () => onLogItem(_quickItems[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickLogChip extends StatelessWidget {
  final _QuickLogItem item;
  final VoidCallback onTap;
  const _QuickLogChip({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.neon200),
        ),
        child: Text(
          '${item.emoji} ${item.label}',
          style: AppTypography.labelMd.copyWith(
            color: AppColors.neon600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ── Parse Result Card ─────────────────────────────────────────────────────────

class _ParseResultCard extends StatelessWidget {
  final _ParseResult result;
  final String? selectedMealType;
  final bool isLogging;
  final ValueChanged<String> onMealTypeSelected;
  final VoidCallback onLog;
  final VoidCallback onEdit;
  final VoidCallback onSearch;

  const _ParseResultCard({
    required this.result,
    required this.selectedMealType,
    required this.isLogging,
    required this.onMealTypeSelected,
    required this.onLog,
    required this.onEdit,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final showWarning = result.parsed && result.confidence >= 0.4 && result.confidence < 0.7;
    final showMealSelector = result.mealType == null || result.mealType!.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: result.parsed ? AppColors.leaf50 : AppColors.error100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: result.parsed ? AppColors.leaf400 : AppColors.error500,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                result.parsed ? '\u2705 \u0938\u092E\u091D \u0917\u090F!' : '\u274C \u0938\u092E\u091D \u0928\u0939\u0940\u0902 \u0906\u092F\u093E',
                style: AppTypography.labelLg.copyWith(
                  color: result.parsed ? AppColors.leaf600 : AppColors.error500,
                ),
              ),
              if (showWarning) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warning100,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.warning500),
                  ),
                  child: Text(
                    'Not sure?',
                    style: AppTypography.labelSm.copyWith(color: AppColors.warning500),
                  ),
                ),
              ],
            ],
          ),
          if (result.parsed) ...[
            const SizedBox(height: 12),
            Text(
              '${result.foodName} \u00B7 ${result.quantity % 1 == 0 ? result.quantity.toInt() : result.quantity} ${result.unit}',
              style: AppTypography.headingMd,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _NutriBadge(
                  icon: '\uD83D\uDD25',
                  label: '${result.calories} kcal',
                  color: AppColors.neon500,
                ),
                const SizedBox(width: 8),
                _NutriBadge(
                  icon: '\uD83D\uDCAA',
                  label: '${result.proteinG.toStringAsFixed(1)}g protein',
                  color: AppColors.leaf500,
                ),
              ],
            ),
            if (showMealSelector) ...[
              const SizedBox(height: 14),
              Text(
                'Meal type?',
                style: AppTypography.labelSm.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _mealTypes.map((mt) {
                    final isSelected = selectedMealType == mt;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onMealTypeSelected(mt);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.neon500.withValues(alpha: 0.12)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected ? AppColors.neon500 : AppColors.surface400,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            _capitalize(mt),
                            style: AppTypography.labelMd.copyWith(
                              color: isSelected ? AppColors.neon600 : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: isLogging ? null : onLog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.neon500,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        elevation: 0,
                      ),
                      child: isLogging
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface100,
                              ),
                            )
                          : Text('Log this', style: AppTypography.labelLg.copyWith(color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _OutlineActionBtn(label: 'Edit', onTap: onEdit),
                const SizedBox(width: 8),
                _OutlineActionBtn(label: 'Search', onTap: onSearch),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              '\u0938\u092E\u091D \u0928\u0939\u0940\u0902 \u0906\u092F\u093E \u{1F605} Try searching manually',
              style: AppTypography.bodyMd.copyWith(color: AppColors.error500),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neon500,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  elevation: 0,
                ),
                child: Text('Search food', style: AppTypography.labelLg.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _NutriBadge extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  const _NutriBadge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surface100,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$icon $label',
        style: AppTypography.labelSm.copyWith(color: color),
      ),
    );
  }
}

class _OutlineActionBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineActionBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.surface400),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
