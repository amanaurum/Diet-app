import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/env.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final workoutsTodayProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final res = await sp
      .from('workout_logs')
      .select()
      .eq('user_id', uid)
      .gte('logged_at', '${today}T00:00:00')
      .order('logged_at', ascending: false);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class GymScannerScreen extends ConsumerStatefulWidget {
  const GymScannerScreen({super.key});

  @override
  ConsumerState<GymScannerScreen> createState() => _GymScannerScreenState();
}

class _GymScannerScreenState extends ConsumerState<GymScannerScreen> {
  final _picker = ImagePicker();
  File? _machineImage;
  bool _identifying = false;
  Map<String, dynamic>? _result;

  Future<void> _captureImage() async {
    HapticFeedback.selectionClick();
    final xfile = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1200, imageQuality: 85);
    if (xfile == null) return;
    setState(() { _machineImage = File(xfile.path); _result = null; });
  }

  Future<void> _pickFromGallery() async {
    final xfile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (xfile == null) return;
    setState(() { _machineImage = File(xfile.path); _result = null; });
  }

  Future<void> _identify() async {
    if (_machineImage == null) return;
    setState(() { _identifying = true; _result = null; });
    HapticFeedback.heavyImpact();

    try {
      final imageB64 = base64Encode(await _machineImage!.readAsBytes());
      final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 90)));
      final response = await dio.post(
        '${Env.backendUrl}/gym-scan/identify',
        data: {'image': imageB64},
      );
      setState(() => _result = response.data as Map<String, dynamic>);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Identification failed: $e'), backgroundColor: AppColors.error500),
        );
      }
    } finally {
      if (mounted) setState(() => _identifying = false);
    }
  }

  Future<void> _logExercise(Map<String, dynamic> exercise) async {
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      await sp.from('workout_logs').insert({
        'user_id': sp.auth.currentUser!.id,
        'machine_name': _result?['machine_name'] ?? 'Unknown',
        'exercise_name': exercise['name'] ?? '',
        'target_muscles': exercise['target_muscles'] ?? [],
        'sets': exercise['sets'] ?? 3,
        'reps': exercise['reps_range'] ?? '10-12',
        'logged_at': DateTime.now().toUtc().toIso8601String(),
      });
      ref.invalidate(workoutsTodayProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged: ${exercise['name']}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error500),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayWorkouts = ref.watch(workoutsTodayProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Gym Machine Scanner', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Camera card
            GestureDetector(
              onTap: _captureImage,
              onLongPress: _pickFromGallery,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: _machineImage != null ? null : AppColors.neutral50,
                  image: _machineImage != null
                      ? DecorationImage(image: FileImage(_machineImage!), fit: BoxFit.cover)
                      : null,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _machineImage != null ? AppColors.leaf500 : AppColors.neutral300,
                    width: _machineImage != null ? 2 : 1,
                  ),
                ),
                child: _machineImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.fitness_center, size: 40, color: AppColors.neutral400),
                          const SizedBox(height: 8),
                          Text('Tap to photograph a gym machine', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500)),
                          Text('Long press for gallery', style: AppTypography.bodySm.copyWith(color: AppColors.neutral300)),
                        ],
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            // Identify button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: (_machineImage == null || _identifying) ? null : _identify,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.info500,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: _identifying
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.search, color: Colors.white),
                label: Text(
                  _identifying ? 'Identifying...' : 'Identify Machine',
                  style: AppTypography.labelLg.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Result
            if (_result != null) _MachineResultCard(result: _result!, onLogExercise: _logExercise),

            // Today's workout log
            Text("Today's Workout", style: AppTypography.headingMd),
            const SizedBox(height: 10),
            todayWorkouts.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (workouts) {
                if (workouts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('No exercises logged today', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                    ),
                  );
                }
                return Column(
                  children: workouts.map((w) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.fitness_center, size: 18, color: AppColors.info500),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w['exercise_name'] as String? ?? '', style: AppTypography.labelMd),
                                Text(
                                  '${w['machine_name'] ?? ''} \u{2022} ${w['sets'] ?? '?'}x${w['reps'] ?? '?'}',
                                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Machine Result Card ──────────────────────────────────────────────────────

class _MachineResultCard extends StatelessWidget {
  final Map<String, dynamic> result;
  final Future<void> Function(Map<String, dynamic>) onLogExercise;
  const _MachineResultCard({required this.result, required this.onLogExercise});

  @override
  Widget build(BuildContext context) {
    final machineName = result['machine_name'] as String? ?? 'Unknown Machine';
    final machineType = result['machine_type'] as String? ?? '';
    final difficulty = result['difficulty'] as String? ?? '';
    final calPer10 = result['calories_per_10min'] as int? ?? 0;
    final exercises = (result['primary_exercises'] as List?) ?? [];
    final muscles = result['muscle_groups'] as Map<String, dynamic>? ?? {};
    final alternatives = (result['alternatives'] as List?) ?? [];
    final warnings = (result['safety_warnings'] as List?)?.cast<String>() ?? [];
    final postTip = result['post_workout_tip'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Machine header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFF0F4FF), Color(0xFFE8EFFF)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(machineName, style: AppTypography.headingMd),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  if (machineType.isNotEmpty) _Tag(machineType, AppColors.info500),
                  if (difficulty.isNotEmpty) _Tag(difficulty, AppColors.saffron500),
                  if (calPer10 > 0) _Tag('~$calPer10 kcal/10min', AppColors.leaf500),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Muscle groups
        if (muscles.isNotEmpty) ...[
          Text('\u{1F4AA} Muscles Targeted', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          if (muscles['primary'] != null)
            Text('Primary: ${(muscles['primary'] as List).join(', ')}', style: AppTypography.bodySm.copyWith(color: AppColors.neutral700)),
          if (muscles['secondary'] != null)
            Text('Secondary: ${(muscles['secondary'] as List).join(', ')}', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
          const SizedBox(height: 12),
        ],

        // Exercises
        if (exercises.isNotEmpty) ...[
          Text('\u{1F3CB}\u{FE0F} Exercises', style: AppTypography.labelLg),
          const SizedBox(height: 6),
          ...exercises.take(5).map((e) {
            final ex = e as Map<String, dynamic>;
            final name = ex['name'] as String? ?? '';
            final sets = ex['sets'] ?? '3';
            final reps = ex['reps_range'] ?? '10-12';
            final tips = (ex['form_tips'] as List?)?.cast<String>() ?? [];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: AppTypography.labelMd)),
                      Text('${sets}x$reps', style: AppTypography.bodySm.copyWith(color: AppColors.info500)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onLogExercise(ex),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.leaf500,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Log', style: AppTypography.bodySm.copyWith(color: Colors.white, fontSize: 10)),
                        ),
                      ),
                    ],
                  ),
                  if (tips.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    ...tips.take(2).map((t) => Text('\u{2022} $t', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500))),
                  ],
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
        ],

        // Safety warnings
        if (warnings.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber, color: AppColors.warning500, size: 18),
                    const SizedBox(width: 8),
                    Text('Safety Tips', style: AppTypography.labelMd.copyWith(color: AppColors.warning500)),
                  ],
                ),
                const SizedBox(height: 6),
                ...warnings.map((w) => Text('\u{2022} $w', style: AppTypography.bodySm.copyWith(color: AppColors.neutral700))),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Alternatives
        if (alternatives.isNotEmpty) ...[
          Text('\u{1F504} Alternatives', style: AppTypography.labelMd),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: alternatives.take(4).map((a) {
              final alt = a as Map;
              return Chip(
                label: Text('${alt['name']}', style: AppTypography.bodySm),
                backgroundColor: AppColors.neutral50,
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
        ],

        // Post-workout tip
        if (postTip.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.leaf50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Text('\u{1F957}', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(child: Text(postTip, style: AppTypography.bodySm.copyWith(color: AppColors.neutral700))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: AppTypography.bodySm.copyWith(color: color, fontSize: 11)),
    );
  }
}
