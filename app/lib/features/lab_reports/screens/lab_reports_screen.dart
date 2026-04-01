import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';
import '../../gamification/providers/gamification_provider.dart';

// ── Provider ──────────────────────────────────────────────────────────────────

final labReportsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final supabase = ref.watch(supabaseProvider);
  final user = ref.watch(authProvider).value;
  if (user == null) return [];
  try {
    final res = await supabase
        .from('lab_reports')
        .select()
        .eq('user_id', user.id)
        .order('report_date', ascending: false)
        .limit(20);
    return (res as List).cast<Map<String, dynamic>>();
  } catch (_) {
    return [];
  }
});

// ── Screen ────────────────────────────────────────────────────────────────────

class LabReportsScreen extends ConsumerStatefulWidget {
  const LabReportsScreen({super.key});

  @override
  ConsumerState<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends ConsumerState<LabReportsScreen> {
  bool _uploading = false;

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(labReportsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface0,
      appBar: AppBar(
        backgroundColor: AppColors.surface0,
        elevation: 0,
        title: const Text('Lab Reports', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.surface300),
        ),
      ),
      body: reportsAsync.when(
        data: (reports) => _Body(
          reports: reports,
          uploading: _uploading,
          onUpload: _uploadReport,
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.neon500)),
        error: (_, __) => const Center(child: Text('Could not load reports', style: AppTypography.bodyMd)),
      ),
    );
  }

  Future<void> _uploadReport() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.bytes == null && file.path == null) return;

    setState(() => _uploading = true);

    try {
      final backendUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:8000';
      final dio = Dio();
      final token = ref.read(supabaseProvider).auth.currentSession?.accessToken ?? '';

      final formData = FormData.fromMap({
        'file': file.bytes != null
            ? MultipartFile.fromBytes(file.bytes!, filename: file.name)
            : await MultipartFile.fromFile(file.path!, filename: file.name),
      });

      final response = await dio.post(
        '$backendUrl/lab-reports/upload',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (mounted) {
        setState(() => _uploading = false);
        ref.invalidate(labReportsProvider);
        unawaited(awardXP(ref, 'lab_report_uploaded', context: context));
        if (response.data != null) {
          _showReportResult(context, response.data as Map<String, dynamic>);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _uploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Upload failed. Make sure the backend is running.'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    }
  }

  void _showReportResult(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (_, ctrl) => _ReportDetailSheet(data: data, scrollController: ctrl),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  final List<Map<String, dynamic>> reports;
  final bool uploading;
  final VoidCallback onUpload;
  const _Body({required this.reports, required this.uploading, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Upload card
        _UploadCard(uploading: uploading, onUpload: onUpload),
        const SizedBox(height: 24),

        if (reports.isEmpty) ...[
          _EmptyState(),
        ] else ...[
          const Text('Previous Reports', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          ...reports.map((r) => _ReportCard(report: r)),
        ],
      ],
    );
  }
}

// ── Upload Card ───────────────────────────────────────────────────────────────

class _UploadCard extends StatelessWidget {
  final bool uploading;
  final VoidCallback onUpload;
  const _UploadCard({required this.uploading, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: uploading ? null : onUpload,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.info500.withValues(alpha: 0.3)),
        ),
        child: uploading
            ? const Center(child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.info500),
                  SizedBox(height: 12),
                  Text('Analyzing your report with AI...'),
                ],
              ))
            : Column(
                children: [
                  const Text('🔬', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  const Text('Upload Blood Report PDF', style: AppTypography.headingMd),
                  const SizedBox(height: 6),
                  Text(
                    'We\'ll extract Vitamin D, B12, HbA1c, TSH, ferritin and more, '
                    'then recommend foods to address any deficiencies.',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.info500,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.upload_file_rounded, color: AppColors.surface100, size: 18),
                        const SizedBox(width: 8),
                        Text('Select PDF', style: AppTypography.labelMd.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Powered by Claude AI · Reports are private and only visible to you',
                    style: AppTypography.bodySm.copyWith(color: AppColors.textDisabled),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }
}

// ── Report Card ───────────────────────────────────────────────────────────────

class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final date = report['report_date'] as String? ?? '';
    final deficiencies = (report['deficiencies'] as List?)?.cast<String>() ?? [];
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surface300),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('🩺', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Blood Report', style: AppTypography.labelMd),
                    Text(date, style: AppTypography.bodySm.copyWith(color: AppColors.textDisabled)),
                  ],
                )),
                if (deficiencies.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning100,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.warning500.withValues(alpha: 0.3)),
                    ),
                    child: Text('${deficiencies.length} low', style: AppTypography.labelSm.copyWith(color: AppColors.warning500)),
                  ),
              ],
            ),
            if (deficiencies.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: deficiencies.take(4).map((d) =>
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.error100,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('⬇ $d', style: AppTypography.bodySm.copyWith(color: AppColors.error500, fontSize: 11)),
                  ),
                ).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (_, ctrl) => _ReportDetailSheet(data: report, scrollController: ctrl),
      ),
    );
  }
}

// ── Report Detail Sheet ───────────────────────────────────────────────────────

class _ReportDetailSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final ScrollController scrollController;
  const _ReportDetailSheet({required this.data, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final markers = data['markers'] as Map<String, dynamic>? ?? {};
    final deficiencies = (data['deficiencies'] as List?)?.cast<String>() ?? [];
    final recommendations = (data['recommendations'] as List?)?.cast<String>() ?? [];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView(
        controller: scrollController,
        children: [
          const SizedBox(height: 12),
          Center(child: Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.surface400, borderRadius: BorderRadius.circular(2)),
          )),
          const SizedBox(height: 20),
          const Row(
            children: [
              Text('🩺', style: TextStyle(fontSize: 32)),
              SizedBox(width: 12),
              Text('Blood Report Analysis', style: AppTypography.headingMd),
            ],
          ),
          const SizedBox(height: 20),

          // Markers grid
          if (markers.isNotEmpty) ...[
            const Text('Test Results', style: AppTypography.headingMd),
            const SizedBox(height: 12),
            ...markers.entries.map((e) => _MarkerRow(name: e.key, data: e.value as Map<String, dynamic>? ?? {})),
            const SizedBox(height: 20),
          ],

          // Deficiencies
          if (deficiencies.isNotEmpty) ...[
            Text('⚠️ Deficiencies Found', style: AppTypography.headingMd.copyWith(color: AppColors.warning500)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warning100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning500.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: deficiencies.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    const Icon(Icons.arrow_downward_rounded, color: AppColors.warning500, size: 16),
                    const SizedBox(width: 8),
                    Text(d, style: AppTypography.bodyMd),
                  ]),
                )).toList(),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Recommendations
          if (recommendations.isNotEmpty) ...[
            const Text('🥗 Food Recommendations', style: AppTypography.headingMd),
            const SizedBox(height: 12),
            ...recommendations.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.leaf50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.leaf100),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24, height: 24,
                      decoration: const BoxDecoration(color: AppColors.leaf500, shape: BoxShape.circle),
                      child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: AppColors.surface100, fontSize: 12, fontWeight: FontWeight.w700))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(e.value, style: AppTypography.bodyMd)),
                  ],
                ),
              ),
            )),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _MarkerRow extends StatelessWidget {
  final String name;
  final Map<String, dynamic> data;
  const _MarkerRow({required this.name, required this.data});

  @override
  Widget build(BuildContext context) {
    final value = data['value'];
    final unit = data['unit'] as String? ?? '';
    final range = data['normal_range'] as String? ?? '';
    final status = data['status'] as String? ?? 'normal';

    if (value == null) return const SizedBox.shrink();

    final Color statusColor;
    final String statusEmoji;
    switch (status) {
      case 'low':   statusColor = AppColors.info500;    statusEmoji = '⬇'; break;
      case 'high':  statusColor = AppColors.error500;   statusEmoji = '⬆'; break;
      default:      statusColor = AppColors.leaf500;    statusEmoji = '✓'; break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(statusEmoji, style: TextStyle(fontSize: 16, color: statusColor)),
          const SizedBox(width: 10),
          Expanded(child: Text(_formatName(name), style: AppTypography.labelMd)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$value $unit', style: AppTypography.labelMd.copyWith(color: statusColor)),
              if (range.isNotEmpty)
                Text('Normal: $range', style: AppTypography.bodySm.copyWith(color: AppColors.textDisabled)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatName(String key) => key
    .replaceAll('_', ' ')
    .split(' ')
    .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
    .join(' ');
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
          const Text('🔬', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text('No reports uploaded', style: AppTypography.headingMd),
          const SizedBox(height: 8),
          Text(
            'Upload your blood report PDF and our AI will extract key markers, identify deficiencies, and suggest foods to fix them.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
