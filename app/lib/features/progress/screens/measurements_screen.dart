import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';

// ── Provider ─────────────────────────────────────────────────────────────────

final measurementsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) return [];
  try {
    final res = await supabase
        .from('body_measurements')
        .select()
        .eq('user_id', user.id)
        .order('measured_at', ascending: false)
        .limit(20);
    return (res as List).cast<Map<String, dynamic>>();
  } catch (_) {
    return [];
  }
});

// ── Screen ────────────────────────────────────────────────────────────────────

class MeasurementsScreen extends ConsumerStatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  ConsumerState<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends ConsumerState<MeasurementsScreen> {
  @override
  Widget build(BuildContext context) {
    final measurementsAsync = ref.watch(measurementsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Body Measurements', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
        actions: [
          TextButton(
            onPressed: () => _showLogModal(context),
            child: Text('Log', style: AppTypography.labelMd.copyWith(color: AppColors.saffron500)),
          ),
        ],
      ),
      body: measurementsAsync.when(
        data: (measurements) => _Body(measurements: measurements),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.saffron500)),
        error: (_, __) => Center(child: Text('Could not load measurements', style: AppTypography.bodyMd)),
      ),
    );
  }

  void _showLogModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _LogMeasurementsSheet(
        onSaved: () => ref.invalidate(measurementsProvider),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  final List<Map<String, dynamic>> measurements;
  const _Body({required this.measurements});

  @override
  Widget build(BuildContext context) {
    if (measurements.isEmpty) {
      return _EmptyState();
    }

    final latest = measurements.first;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Latest snapshot card
        _LatestCard(data: latest),
        const SizedBox(height: 20),
        // WHtR insight
        if (latest['waist_cm'] != null && latest['height_cm'] != null)
          _WhtrCard(
            waistCm: (latest['waist_cm'] as num).toDouble(),
            heightCm: (latest['height_cm'] as num).toDouble(),
          ),
        if (latest['waist_cm'] != null && latest['height_cm'] != null)
          const SizedBox(height: 20),
        // History
        Text('History', style: AppTypography.headingMd),
        const SizedBox(height: 12),
        ...measurements.map((m) => _HistoryRow(data: m)),
      ],
    );
  }
}

// ── Latest Card ───────────────────────────────────────────────────────────────

class _LatestCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _LatestCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.warmGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.saffron100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('📐', style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text('Latest Measurements', style: AppTypography.headingMd),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (data['waist_cm'] != null)
                _MeasurementChip('👗', 'Waist', '${data['waist_cm']}cm', AppColors.saffron500),
              if (data['hip_cm'] != null)
                _MeasurementChip('📏', 'Hip', '${data['hip_cm']}cm', AppColors.leaf500),
              if (data['chest_cm'] != null)
                _MeasurementChip('💪', 'Chest', '${data['chest_cm']}cm', AppColors.info500),
              if (data['arm_cm'] != null)
                _MeasurementChip('💪', 'Arm', '${data['arm_cm']}cm', AppColors.turmeric500),
              if (data['weight_kg'] != null)
                _MeasurementChip('⚖️', 'Weight', '${data['weight_kg']}kg', AppColors.neutral600),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeasurementChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;
  const _MeasurementChip(this.emoji, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$emoji $label', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
          const SizedBox(height: 2),
          Text(value, style: AppTypography.labelMd.copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ── WHtR Card (Waist-to-Height Ratio) ─────────────────────────────────────────

class _WhtrCard extends StatelessWidget {
  final double waistCm;
  final double heightCm;
  const _WhtrCard({required this.waistCm, required this.heightCm});

  @override
  Widget build(BuildContext context) {
    final whtr = waistCm / heightCm;
    final String category;
    final Color color;
    final String emoji;

    if (whtr < 0.43) {
      category = 'Slim'; color = AppColors.info500; emoji = '📉';
    } else if (whtr < 0.53) {
      category = 'Healthy'; color = AppColors.leaf500; emoji = '✅';
    } else if (whtr < 0.58) {
      category = 'Overweight Risk'; color = AppColors.warning500; emoji = '⚠️';
    } else {
      category = 'High Cardiometabolic Risk'; color = AppColors.error500; emoji = '🔴';
    }

    final pos = ((whtr - 0.35) / 0.35).clamp(0.0, 1.0);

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
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Waist-to-Height Ratio', style: AppTypography.headingMd),
              const Spacer(),
              Text(
                whtr.toStringAsFixed(2),
                style: AppTypography.numericLg.copyWith(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(category, style: AppTypography.labelMd.copyWith(color: color)),
          const SizedBox(height: 8),
          Text(
            'WHtR is a stronger CVD risk predictor than BMI for South Asians. '
            'Target: keep waist < 50% of your height.',
            style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 16),
          // Scale bar
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Row(
                  children: [
                    Expanded(child: Container(height: 8, color: AppColors.info500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 8, color: AppColors.leaf500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 8, color: AppColors.warning500.withValues(alpha: 0.3))),
                    Expanded(child: Container(height: 8, color: AppColors.error500.withValues(alpha: 0.3))),
                  ],
                ),
              ),
              Positioned(
                left: pos * (MediaQuery.of(context).size.width - 72) - 6,
                top: -4,
                child: Container(
                  width: 16, height: 16,
                  decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(child: Text('Slim', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.neutral400))),
              Expanded(child: Text('Healthy', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.neutral400))),
              Expanded(child: Text('Over', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.neutral400))),
              Expanded(child: Text('High Risk', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.neutral400))),
            ],
          ),
        ],
      ),
    );
  }
}

// ── History Row ───────────────────────────────────────────────────────────────

class _HistoryRow extends StatelessWidget {
  final Map<String, dynamic> data;
  const _HistoryRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final date = data['measured_at'] != null
        ? DateTime.parse(data['measured_at'] as String)
        : DateTime.now();
    final dateStr = '${date.day}/${date.month}/${date.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: Row(
        children: [
          Text(dateStr, style: AppTypography.labelMd),
          const Spacer(),
          if (data['waist_cm'] != null)
            _MiniStat('W', '${data['waist_cm']}'),
          if (data['hip_cm'] != null)
            _MiniStat('H', '${data['hip_cm']}'),
          if (data['weight_kg'] != null)
            _MiniStat('⚖', '${data['weight_kg']}kg'),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 12),
    child: RichText(
      text: TextSpan(
        style: AppTypography.bodySm,
        children: [
          TextSpan(text: '$label: ', style: const TextStyle(color: AppColors.neutral400)),
          TextSpan(text: value, style: const TextStyle(color: AppColors.neutral700, fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📐', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('No measurements yet', style: AppTypography.headingMd),
          const SizedBox(height: 8),
          Text(
            'Log your waist, hip, and chest measurements to track body composition changes alongside weight.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

// ── Log Measurements Sheet ────────────────────────────────────────────────────

class _LogMeasurementsSheet extends ConsumerStatefulWidget {
  final VoidCallback onSaved;
  const _LogMeasurementsSheet({required this.onSaved});

  @override
  ConsumerState<_LogMeasurementsSheet> createState() => _LogMeasurementsSheetState();
}

class _LogMeasurementsSheetState extends ConsumerState<_LogMeasurementsSheet> {
  final _waistCtrl   = TextEditingController();
  final _hipCtrl     = TextEditingController();
  final _chestCtrl   = TextEditingController();
  final _armCtrl     = TextEditingController();
  final _weightCtrl  = TextEditingController();
  final _heightCtrl  = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _waistCtrl.dispose(); _hipCtrl.dispose(); _chestCtrl.dispose();
    _armCtrl.dispose(); _weightCtrl.dispose(); _heightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.neutral200, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text('Log Measurements', style: AppTypography.headingMd),
          const SizedBox(height: 4),
          Text('Enter what you have — all fields are optional', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _MeasField(_waistCtrl,  '👗 Waist', 'cm')),
            const SizedBox(width: 12),
            Expanded(child: _MeasField(_hipCtrl,    '📏 Hip',   'cm')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _MeasField(_chestCtrl,  '💪 Chest', 'cm')),
            const SizedBox(width: 12),
            Expanded(child: _MeasField(_armCtrl,    '💪 Arm',   'cm')),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _MeasField(_weightCtrl, '⚖️ Weight', 'kg')),
            const SizedBox(width: 12),
            Expanded(child: _MeasField(_heightCtrl, '📏 Height', 'cm')),
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saffron500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                elevation: 0,
              ),
              child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text('Save Measurements', style: AppTypography.labelLg),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final data = <String, dynamic>{};
    if (_waistCtrl.text.isNotEmpty)  data['waist_cm']  = double.tryParse(_waistCtrl.text);
    if (_hipCtrl.text.isNotEmpty)    data['hip_cm']    = double.tryParse(_hipCtrl.text);
    if (_chestCtrl.text.isNotEmpty)  data['chest_cm']  = double.tryParse(_chestCtrl.text);
    if (_armCtrl.text.isNotEmpty)    data['arm_cm']    = double.tryParse(_armCtrl.text);
    if (_weightCtrl.text.isNotEmpty) data['weight_kg'] = double.tryParse(_weightCtrl.text);
    if (_heightCtrl.text.isNotEmpty) data['height_cm'] = double.tryParse(_heightCtrl.text);
    if (data.isEmpty) { Navigator.pop(context); return; }

    setState(() => _saving = true);
    try {
      final supabase = ref.read(supabaseProvider);
      final user = ref.read(authProvider).value;
      data['user_id'] = user?.id;
      data['measured_at'] = DateTime.now().toUtc().toIso8601String();
      await supabase.from('body_measurements').insert(data);
      HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Measurements saved!'), backgroundColor: AppColors.leaf500),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e'), backgroundColor: AppColors.error500),
        );
      }
    }
  }
}

class _MeasField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String suffix;
  const _MeasField(this.controller, this.label, this.suffix);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
        suffixText: suffix,
        suffixStyle: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
        filled: true,
        fillColor: AppColors.neutral50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neutral200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neutral200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.saffron400, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}
