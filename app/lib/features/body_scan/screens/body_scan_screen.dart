import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/env.dart';
import '../../auth/providers/auth_provider.dart';
import '../../exercise/models/workout_plan_models.dart';
import '../../gamification/providers/gamification_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final bodyScanHistoryProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final res = await sp
      .from('body_scans')
      .select()
      .eq('user_id', uid)
      .order('scanned_at', ascending: false)
      .limit(20);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class BodyScanScreen extends ConsumerStatefulWidget {
  const BodyScanScreen({super.key});

  @override
  ConsumerState<BodyScanScreen> createState() => _BodyScanScreenState();
}

class _BodyScanScreenState extends ConsumerState<BodyScanScreen> {
  final _picker = ImagePicker();
  File? _frontImage;
  File? _sideImage;
  File? _backImage;
  bool _analyzing = false;
  Map<String, dynamic>? _result;

  Future<void> _pickImage(String pose) async {
    HapticFeedback.selectionClick();
    final xfile = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1200, imageQuality: 85);
    if (xfile == null) return;
    setState(() {
      switch (pose) {
        case 'front': _frontImage = File(xfile.path);
        case 'side':  _sideImage = File(xfile.path);
        case 'back':  _backImage = File(xfile.path);
      }
    });
  }

  Future<void> _pickFromGallery(String pose) async {
    HapticFeedback.selectionClick();
    final xfile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (xfile == null) return;
    setState(() {
      switch (pose) {
        case 'front': _frontImage = File(xfile.path);
        case 'side':  _sideImage = File(xfile.path);
        case 'back':  _backImage = File(xfile.path);
      }
    });
  }

  Future<void> _analyze() async {
    if (_frontImage == null || _sideImage == null || _backImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture all 3 poses (front, side, back)')),
      );
      return;
    }
    setState(() { _analyzing = true; _result = null; });
    HapticFeedback.heavyImpact();

    try {
      final frontB64 = base64Encode(await _frontImage!.readAsBytes());
      final sideB64 = base64Encode(await _sideImage!.readAsBytes());
      final backB64 = base64Encode(await _backImage!.readAsBytes());

      final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 120)));
      final response = await dio.post(
        '${Env.backendUrl}/body-scan/analyze',
        data: {
          'front_image': frontB64,
          'side_image': sideB64,
          'back_image': backB64,
        },
      );
      setState(() => _result = response.data as Map<String, dynamic>);
      ref.invalidate(bodyScanHistoryProvider);
      unawaited(awardXP(ref, 'body_scan', context: context));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e'), backgroundColor: AppColors.error500),
        );
      }
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(bodyScanHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Body Scanner', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // How it works
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFF8EF), Color(0xFFFEF0D7)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('\u{1F4F8} How It Works', style: AppTypography.labelLg),
                  const SizedBox(height: 8),
                  Text(
                    '1. Take 3 photos: Front, Side, and Back\n'
                    '2. AI analyzes body type, posture, and composition\n'
                    '3. Get personalized exercise + diet recommendations',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Photo capture grid
            const Text('Capture Photos', style: AppTypography.labelLg),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _PhotoTile(label: 'Front', file: _frontImage, onCamera: () => _pickImage('front'), onGallery: () => _pickFromGallery('front'))),
                const SizedBox(width: 10),
                Expanded(child: _PhotoTile(label: 'Side', file: _sideImage, onCamera: () => _pickImage('side'), onGallery: () => _pickFromGallery('side'))),
                const SizedBox(width: 10),
                Expanded(child: _PhotoTile(label: 'Back', file: _backImage, onCamera: () => _pickImage('back'), onGallery: () => _pickFromGallery('back'))),
              ],
            ),
            const SizedBox(height: 20),

            // Analyze button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _analyzing ? null : _analyze,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.neon500,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: _analyzing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.auto_awesome, color: Colors.white),
                label: Text(
                  _analyzing ? 'Analyzing with AI...' : 'Analyze My Body',
                  style: AppTypography.labelLg.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Result
            if (_result != null) ...[
              _BodyScanResultCard(result: _result!),
              if ((_result!['exercise_plan'] as List?)?.isNotEmpty == true)
                _GenerateWorkoutButton(
                  exercisePlan: _result!['exercise_plan'] as List,
                  scanResult: _result!,
                ),
              const SizedBox(height: 12),
            ],

            // History
            if (_result == null) ...[
              const Text('Scan History', style: AppTypography.headingMd),
              const SizedBox(height: 10),
              historyAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (scans) {
                  if (scans.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('No scans yet. Take your first!', style: AppTypography.bodyMd.copyWith(color: AppColors.textDisabled)),
                      ),
                    );
                  }
                  return Column(
                    children: scans.take(5).map((s) {
                      final bodyType = s['body_type'] as String? ?? 'Unknown';
                      final fat = s['body_fat_range'] as String? ?? '?';
                      final symmetry = (s['symmetry_score'] as num?)?.toDouble();
                      final date = DateTime.tryParse(s['scanned_at'] ?? '');
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surface400),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.surface300,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(child: Text('\u{1F3CB}\u{FE0F}', style: TextStyle(fontSize: 22))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(bodyType, style: AppTypography.labelMd),
                                  Text('Body fat: $fat', style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (symmetry != null) Text('${symmetry.toStringAsFixed(1)}/10', style: AppTypography.labelMd.copyWith(color: AppColors.leaf500)),
                                if (date != null) Text('${date.day}/${date.month}', style: AppTypography.bodySm.copyWith(color: AppColors.textDisabled, fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Photo Tile ───────────────────────────────────────────────────────────────

class _PhotoTile extends StatelessWidget {
  final String label;
  final File? file;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  const _PhotoTile({required this.label, this.file, required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCamera,
      onLongPress: onGallery,
      child: AspectRatio(
        aspectRatio: 0.65,
        child: Container(
          decoration: BoxDecoration(
            color: file != null ? null : AppColors.surface200,
            image: file != null ? DecorationImage(image: FileImage(file!), fit: BoxFit.cover) : null,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: file != null ? AppColors.leaf500 : AppColors.textDisabled,
              width: file != null ? 2 : 1,
            ),
          ),
          child: file == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_outlined, color: AppColors.textDisabled, size: 28),
                    const SizedBox(height: 4),
                    Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary)),
                  ],
                )
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.leaf500.withValues(alpha: 0.85),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(13)),
                    ),
                    child: Text(label, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(color: AppColors.surface100, fontSize: 10)),
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Result Card ──────────────────────────────────────────────────────────────

class _BodyScanResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  const _BodyScanResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final bodyType = result['body_type'] as String? ?? 'Unknown';
    final fatRange = result['body_fat_range'] as String? ?? '?';
    final fatDist = result['fat_distribution'] as String? ?? '';
    final symmetry = (result['symmetry_score'] as num?)?.toDouble() ?? 0;
    final posture = (result['posture_issues'] as List?)?.cast<String>() ?? [];
    final problems = (result['problem_areas'] as List?) ?? [];
    final exercises = (result['exercise_plan'] as List?) ?? [];
    final dietary = (result['dietary_adjustments'] as List?)?.cast<String>() ?? [];
    final risks = (result['south_asian_risk_flags'] as List?)?.cast<String>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Analysis Results', style: AppTypography.headingMd),
        const SizedBox(height: 12),

        // Summary row
        Row(
          children: [
            _ResultChip(label: 'Body Type', value: bodyType, color: AppColors.neon500),
            const SizedBox(width: 8),
            _ResultChip(label: 'Body Fat', value: fatRange, color: AppColors.info500),
            const SizedBox(width: 8),
            _ResultChip(label: 'Symmetry', value: '${symmetry.toStringAsFixed(1)}/10', color: AppColors.leaf500),
          ],
        ),
        const SizedBox(height: 8),
        if (fatDist.isNotEmpty)
          Text('Fat distribution: $fatDist', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 16),

        // Posture issues
        if (posture.isNotEmpty) ...[
          const Text('\u{1F9CD} Posture Issues', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          ...posture.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                const Icon(Icons.warning_amber, size: 16, color: AppColors.warning500),
                const SizedBox(width: 8),
                Expanded(child: Text(p, style: AppTypography.bodySm)),
              ],
            ),
          )),
          const SizedBox(height: 12),
        ],

        // Problem areas
        if (problems.isNotEmpty) ...[
          const Text('\u{1F3AF} Problem Areas', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          ...problems.take(5).map((p) {
            final area = (p as Map)['area'] as String? ?? '';
            final severity = p['severity'] as String? ?? 'low';
            final rec = p['recommendation'] as String? ?? '';
            final sevColor = severity == 'high' ? AppColors.error500 : severity == 'medium' ? AppColors.warning500 : AppColors.leaf500;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: sevColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sevColor.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(area, style: AppTypography.labelMd),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: sevColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                        child: Text(severity, style: AppTypography.bodySm.copyWith(color: sevColor, fontSize: 10)),
                      ),
                    ],
                  ),
                  if (rec.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(rec, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Exercise plan
        if (exercises.isNotEmpty) ...[
          const Text('\u{1F4AA} Recommended Exercises', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          ...exercises.take(7).map((e) {
            final ex = e as Map;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.surface400),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ex['exercise_name'] as String? ?? '', style: AppTypography.labelMd),
                        Text(
                          '${ex['target_area'] ?? ''} \u{2022} ${ex['sets'] ?? '?'}x${ex['reps'] ?? '?'}',
                          style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Dietary adjustments
        if (dietary.isNotEmpty) ...[
          const Text('\u{1F957} Dietary Adjustments', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          ...dietary.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('\u{2022} '),
                Expanded(child: Text(d, style: AppTypography.bodySm)),
              ],
            ),
          )),
          const SizedBox(height: 12),
        ],

        // South Asian risk flags
        if (risks.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.health_and_safety, color: AppColors.error500, size: 18),
                    const SizedBox(width: 8),
                    Text('South Asian Health Flags', style: AppTypography.labelMd.copyWith(color: AppColors.error500)),
                  ],
                ),
                const SizedBox(height: 6),
                ...risks.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('\u{2022} $r', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                )),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}

// ── Generate Workout Button ────────────────────────────────────────────────────

/// Calls POST /workout-plans/generate with the body_scan_id from the scan
/// result, then navigates to WorkoutPlanScreen with the generated plan.
class _GenerateWorkoutButton extends ConsumerStatefulWidget {
  final List exercisePlan;
  final Map<String, dynamic> scanResult;
  const _GenerateWorkoutButton({
    required this.exercisePlan,
    required this.scanResult,
  });

  @override
  ConsumerState<_GenerateWorkoutButton> createState() =>
      _GenerateWorkoutButtonState();
}

class _GenerateWorkoutButtonState
    extends ConsumerState<_GenerateWorkoutButton> {
  bool _loading = false;

  Future<void> _generatePlan() async {
    if (_loading) return;
    setState(() => _loading = true);
    HapticFeedback.heavyImpact();

    try {
      final sp = ref.read(supabaseProvider);
      final token = sp.auth.currentSession?.accessToken;

      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 60),
        headers: token != null ? {'Authorization': 'Bearer $token'} : null,
      ));

      final scanId = widget.scanResult['scan_id'] as String?;

      final response = await dio.post(
        '${Env.backendUrl}/workout-plans/generate',
        data: {
          if (scanId != null) 'body_scan_id': scanId,
          'focus_areas': [],
          'equipment_available': ['bodyweight'],
          'duration_minutes': 30,
          'fitness_level': 'beginner',
        },
      );

      if (!mounted) return;
      final plan = WorkoutPlanResponse.fromJson(
          response.data as Map<String, dynamic>);
      context.push(AppRoutes.workoutPlan, extra: plan);
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate plan: ${e.message}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: GestureDetector(
        onTap: _generatePlan,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.electric500, AppColors.electric600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppColors.electricGlow(opacity: 0.25),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_loading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              else
                const Icon(Icons.fitness_center_rounded,
                    color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                _loading ? 'Generating...' : 'Generate Workout Plan',
                style: AppTypography.labelLg.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ResultChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value, style: AppTypography.labelMd.copyWith(color: color), textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textTertiary, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
