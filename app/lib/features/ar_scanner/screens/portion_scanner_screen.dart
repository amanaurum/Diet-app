import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/env.dart';
import '../../../shared/widgets/thali_button.dart';

// ── Reference object model ────────────────────────────────────────────────────

enum ReferenceObject {
  coin1Rupee(
    id: 'coin_1_rupee',
    label: 'Indian 1\u20B9 coin',
    emoji: '\u{1FA99}',
    diameterMm: 25.0,
  ),
  creditCard(
    id: 'credit_card',
    label: 'Credit card',
    emoji: '\u{1F4B3}',
    diameterMm: 85.6,
  ),
  teaspoon(
    id: 'teaspoon',
    label: 'Teaspoon',
    emoji: '\u{1F944}',
    diameterMm: 18.0,
  );

  const ReferenceObject({
    required this.id,
    required this.label,
    required this.emoji,
    required this.diameterMm,
  });

  final String id;
  final String label;
  final String emoji;
  final double diameterMm;

  String get displayLabel => '$emoji $label (${diameterMm.toStringAsFixed(0)}mm)';
}

// ── Portion scan result model ─────────────────────────────────────────────────

class PortionScanResult {
  final String foodName;
  final double estimatedWeightG;
  final double confidence;
  final String reasoning;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final List<String> alternatives;

  const PortionScanResult({
    required this.foodName,
    required this.estimatedWeightG,
    required this.confidence,
    required this.reasoning,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.alternatives,
  });

  factory PortionScanResult.fromJson(Map<String, dynamic> json) {
    return PortionScanResult(
      foodName: json['food_name'] as String? ?? 'Unknown Food',
      estimatedWeightG: _toDouble(json['estimated_weight_g']),
      confidence: _toDouble(json['confidence']),
      reasoning: json['reasoning'] as String? ?? '',
      calories: _toDouble(json['calories']),
      proteinG: _toDouble(json['protein_g']),
      carbsG: _toDouble(json['carbs_g']),
      fatG: _toDouble(json['fat_g']),
      fiberG: _toDouble(json['fiber_g']),
      alternatives: (json['alternatives'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}

// ── Scanner phase enum ────────────────────────────────────────────────────────

enum _ScanPhase { viewfinder, processing, results, error, permissionDenied, noCameras }

// ── Processing steps ──────────────────────────────────────────────────────────

const _processingSteps = [
  '\u{1F4D0} Measuring reference object',
  '\u{1F37D}\uFE0F Identifying food',
  '\u2696\uFE0F Estimating weight',
  '\u2705 Done!',
];

// ── Portion Scanner Screen ────────────────────────────────────────────────────

class PortionScannerScreen extends ConsumerStatefulWidget {
  final String mealType;

  const PortionScannerScreen({super.key, required this.mealType});

  @override
  ConsumerState<PortionScannerScreen> createState() => _PortionScannerScreenState();
}

class _PortionScannerScreenState extends ConsumerState<PortionScannerScreen>
    with TickerProviderStateMixin {
  // Camera
  CameraController? _cameraController;
  bool _torchOn = false;

  // State
  _ScanPhase _phase = _ScanPhase.viewfinder;
  PortionScanResult? _result;
  String _errorMessage = '';
  Uint8List? _capturedImageBytes;

  // Reference selection
  ReferenceObject _selectedReference = ReferenceObject.coin1Rupee;
  bool _showCustomInput = false;
  final _customSizeCtrl = TextEditingController();

  // Processing step index
  int _processingStep = 0;
  Timer? _stepTimer;

  // Pulsing guide animation
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  // Bracket corner animation
  late final AnimationController _bracketCtrl;
  late final Animation<double> _bracketAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _bracketCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _bracketAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _bracketCtrl, curve: Curves.easeInOut),
    );

    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _pulseCtrl.dispose();
    _bracketCtrl.dispose();
    _stepTimer?.cancel();
    _customSizeCtrl.dispose();
    super.dispose();
  }

  // ── Camera init ───────────────────────────────────────────────────────────

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    if (status.isDenied || status.isPermanentlyDenied) {
      setState(() => _phase = _ScanPhase.permissionDenied);
      return;
    }

    final cameras = await availableCameras();
    if (!mounted) return;

    if (cameras.isEmpty) {
      setState(() => _phase = _ScanPhase.noCameras);
      return;
    }

    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) setState(() {});
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _phase = _ScanPhase.error;
          _errorMessage = 'Camera error: ${e.description ?? 'Unknown error'}';
        });
      }
    }
  }

  // ── Capture ───────────────────────────────────────────────────────────────

  Future<void> _captureAndAnalyse() async {
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    HapticFeedback.mediumImpact();

    try {
      final file = await ctrl.takePicture();
      final bytes = await File(file.path).readAsBytes();

      if (!mounted) return;

      setState(() {
        _capturedImageBytes = bytes;
        _phase = _ScanPhase.processing;
        _processingStep = 0;
      });

      _startProcessingSteps();
      await _sendToBackend(bytes);
    } on CameraException catch (e) {
      if (mounted) {
        _showError('Failed to capture image: ${e.description ?? 'Unknown error'}');
      }
    }
  }

  void _startProcessingSteps() {
    _stepTimer?.cancel();
    int step = 0;
    _stepTimer = Timer.periodic(const Duration(milliseconds: 850), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      step++;
      if (step >= _processingSteps.length) {
        t.cancel();
        return;
      }
      setState(() => _processingStep = step);
    });
  }

  Future<void> _sendToBackend(Uint8List bytes) async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 45),
      ));

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: 'scan.jpg'),
        'reference_object': _selectedReference.id,
        'meal_type': widget.mealType,
      });

      final response = await dio.post(
        '${Env.backendUrl}/scan/portion',
        data: formData,
      );

      _stepTimer?.cancel();
      if (!mounted) return;

      final data = response.data as Map<String, dynamic>;
      final result = PortionScanResult.fromJson(data);

      setState(() {
        _result = result;
        _processingStep = _processingSteps.length - 1;
        _phase = _ScanPhase.results;
      });

      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) _showResultsSheet();
    } on DioException catch (e) {
      _stepTimer?.cancel();
      if (!mounted) return;
      final msg = e.response?.statusCode == 422
          ? 'Couldn\'t estimate — try in better lighting or move the reference object closer to the food'
          : 'Couldn\'t estimate — try in better lighting or move the reference object closer to the food';
      _showError(msg);
    } catch (_) {
      _stepTimer?.cancel();
      if (!mounted) return;
      _showError('Couldn\'t estimate — try in better lighting or move the reference object closer to the food');
    }
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
      _phase = _ScanPhase.error;
    });
  }

  void _resetToViewfinder() {
    setState(() {
      _phase = _ScanPhase.viewfinder;
      _capturedImageBytes = null;
      _result = null;
      _errorMessage = '';
      _processingStep = 0;
    });
  }

  // ── Results bottom sheet ──────────────────────────────────────────────────

  void _showResultsSheet() {
    if (_result == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (_) => _ResultsSheet(
        result: _result!,
        mealType: widget.mealType,
        capturedImageBytes: _capturedImageBytes,
        onUseThis: _useResult,
        onTryAgain: () {
          Navigator.pop(context);
          _resetToViewfinder();
        },
      ),
    ).then((_) {
      if (mounted && _phase == _ScanPhase.results) {
        _resetToViewfinder();
      }
    });
  }

  void _useResult(double weightG) {
    Navigator.pop(context); // close sheet
    context.pop(); // pop scanner
    context.push(AppRoutes.foodSearch, extra: widget.mealType);
  }

  // ── Toggle torch ──────────────────────────────────────────────────────────

  Future<void> _toggleTorch() async {
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    HapticFeedback.selectionClick();
    try {
      await ctrl.setFlashMode(_torchOn ? FlashMode.off : FlashMode.torch);
      if (mounted) setState(() => _torchOn = !_torchOn);
    } catch (_) {
      // Flash not supported on this device — silently ignore
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: switch (_phase) {
        _ScanPhase.permissionDenied => _PermissionDeniedView(
            onGrant: () async {
              await openAppSettings();
            },
          ),
        _ScanPhase.noCameras => _NoCameraView(onBack: () => context.pop()),
        _ScanPhase.viewfinder => _buildViewfinder(),
        _ScanPhase.processing => _buildProcessing(),
        _ScanPhase.results => _buildFrozenFrame(),
        _ScanPhase.error => _buildError(),
      },
    );
  }

  // ── Viewfinder ────────────────────────────────────────────────────────────

  Widget _buildViewfinder() {
    final ctrl = _cameraController;
    final isReady = ctrl != null && ctrl.value.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera preview
        if (isReady)
          CameraPreview(ctrl)
        else
          const ColoredBox(
            color: Colors.black,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.saffron500),
            ),
          ),

        // Dual-zone overlay
        if (isReady) _DualZoneOverlay(bracketAnim: _bracketAnim),

        // Pulsing guide dot
        if (isReady)
          Positioned(
            left: 0,
            right: 0,
            bottom: 180,
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Transform.scale(
                  scale: _pulseAnim.value,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.saffron400.withValues(alpha: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.saffron500.withValues(alpha: 0.5),
                          blurRadius: 12,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Top bar
        _TopBar(
          torchOn: _torchOn,
          onBack: () => context.pop(),
          onTorch: _toggleTorch,
        ),

        // Bottom controls
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BottomControls(
            selectedReference: _selectedReference,
            showCustomInput: _showCustomInput,
            customSizeCtrl: _customSizeCtrl,
            onReferenceChanged: (ref) {
              HapticFeedback.selectionClick();
              setState(() {
                _selectedReference = ref;
                _showCustomInput = false;
              });
            },
            onCustomTap: () {
              HapticFeedback.selectionClick();
              setState(() => _showCustomInput = !_showCustomInput);
            },
            onCapture: isReady ? _captureAndAnalyse : null,
          ),
        ),
      ],
    );
  }

  // ── Processing ────────────────────────────────────────────────────────────

  Widget _buildProcessing() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Frozen captured frame
        if (_capturedImageBytes != null)
          Image.memory(_capturedImageBytes!, fit: BoxFit.cover)
        else
          const ColoredBox(color: Colors.black),

        // Frosted blur + dark tint
        BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(color: Colors.black.withValues(alpha: 0.55)),
        ),

        // Processing card
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    color: AppColors.saffron500,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Annapurna is estimating your portion...',
                  style: AppTypography.headingMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Analysing food boundaries, reference size & density...',
                  style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ..._processingSteps.asMap().entries.map((entry) {
                  final i = entry.key;
                  final step = entry.value;
                  final isDone = i < _processingStep;
                  final isActive = i == _processingStep;
                  final isPending = i > _processingStep;
                  return _ProcessingStep(
                    label: step,
                    isDone: isDone,
                    isActive: isActive,
                    isPending: isPending,
                    index: i,
                  );
                }),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 250.ms)
              .scale(begin: const Offset(0.92, 0.92), duration: 300.ms, curve: Curves.easeOut),
        ),
      ],
    );
  }

  // ── Results frozen frame (behind bottom sheet) ────────────────────────────

  Widget _buildFrozenFrame() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_capturedImageBytes != null)
          Image.memory(_capturedImageBytes!, fit: BoxFit.cover)
        else
          const ColoredBox(color: Colors.black),
        Container(color: Colors.black.withValues(alpha: 0.4)),
        _TopBar(
          torchOn: _torchOn,
          onBack: () {
            _resetToViewfinder();
          },
          onTorch: null,
        ),
      ],
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────

  Widget _buildError() {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_capturedImageBytes != null)
          Image.memory(_capturedImageBytes!, fit: BoxFit.cover)
        else
          const ColoredBox(color: Colors.black),
        BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(color: Colors.black.withValues(alpha: 0.6)),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.error100,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('\u{1F50D}', style: TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Estimation failed', style: AppTypography.headingMd, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  _errorMessage,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ThaliButton(
                  label: 'Try Again',
                  onTap: _resetToViewfinder,
                ),
                const SizedBox(height: 10),
                ThaliButton(
                  label: 'Search Manually',
                  variant: ThaliButtonVariant.secondary,
                  onTap: () {
                    context.pop();
                    context.push(AppRoutes.foodSearch, extra: widget.mealType);
                  },
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 250.ms)
              .slideY(begin: 0.1, end: 0, duration: 300.ms),
        ),
        _TopBar(
          torchOn: false,
          onBack: () => context.pop(),
          onTorch: null,
        ),
      ],
    );
  }
}

// ── Top Bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool torchOn;
  final VoidCallback onBack;
  final VoidCallback? onTorch;

  const _TopBar({
    required this.torchOn,
    required this.onBack,
    required this.onTorch,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            color: Colors.black.withValues(alpha: 0.35),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onBack();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Portion Scanner',
                    style: AppTypography.headingMd.copyWith(
                      color: Colors.white,
                      shadows: [
                        const Shadow(color: Colors.black54, blurRadius: 6),
                      ],
                    ),
                  ),
                ),
                if (onTorch != null)
                  GestureDetector(
                    onTap: onTorch,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: torchOn
                            ? AppColors.saffron400.withValues(alpha: 0.9)
                            : Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: torchOn
                              ? AppColors.saffron300
                              : Colors.white.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Dual Zone Overlay ─────────────────────────────────────────────────────────

class _DualZoneOverlay extends StatelessWidget {
  final Animation<double> bracketAnim;

  const _DualZoneOverlay({required this.bracketAnim});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top + 70;
    final bottomPad = 200.0;
    final availH = size.height - topPad - bottomPad;
    const zoneH = 240.0;
    final zoneTop = topPad + (availH - zoneH) / 2;
    const hPad = 20.0;
    final totalW = size.width - hPad * 2;
    final foodW = totalW * 0.6;
    final refW = totalW * 0.4 - 8;

    return Stack(
      children: [
        // Dark background overlay (with two cutouts)
        CustomPaint(
          painter: _DualZonePainter(
            foodRect: Rect.fromLTWH(hPad, zoneTop, foodW, zoneH),
            refRect: Rect.fromLTWH(hPad + foodW + 8, zoneTop, refW, zoneH),
          ),
          child: SizedBox.expand(),
        ),

        // Food zone label
        Positioned(
          left: hPad + 10,
          top: zoneTop + 10,
          child: _ZoneLabel(emoji: '\u{1F37D}\uFE0F', label: 'Food'),
        ),

        // Reference zone label
        Positioned(
          left: hPad + foodW + 18,
          top: zoneTop + 10,
          child: _ZoneLabel(emoji: '\u{1FA99}', label: 'Reference'),
        ),

        // Animated corner brackets — food zone
        AnimatedBuilder(
          animation: bracketAnim,
          builder: (_, __) => Opacity(
            opacity: bracketAnim.value,
            child: _ZoneBrackets(
              rect: Rect.fromLTWH(hPad, zoneTop, foodW, zoneH),
              color: AppColors.saffron400,
            ),
          ),
        ),

        // Animated corner brackets — reference zone
        AnimatedBuilder(
          animation: bracketAnim,
          builder: (_, __) => Opacity(
            opacity: bracketAnim.value,
            child: _ZoneBrackets(
              rect: Rect.fromLTWH(hPad + foodW + 8, zoneTop, refW, zoneH),
              color: AppColors.leaf400,
            ),
          ),
        ),
      ],
    );
  }
}

class _ZoneLabel extends StatelessWidget {
  final String emoji;
  final String label;

  const _ZoneLabel({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: Colors.white,
              fontSize: 11,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _DualZonePainter extends CustomPainter {
  final Rect foodRect;
  final Rect refRect;

  const _DualZonePainter({required this.foodRect, required this.refRect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.6);

    final outer = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final foodCutout = Path()
      ..addRRect(RRect.fromRectAndRadius(foodRect, const Radius.circular(14)));
    final refCutout = Path()
      ..addRRect(RRect.fromRectAndRadius(refRect, const Radius.circular(14)));

    final combined = Path.combine(
      PathOperation.difference,
      Path.combine(PathOperation.difference, outer, foodCutout),
      refCutout,
    );

    canvas.drawPath(combined, paint);
  }

  @override
  bool shouldRepaint(_DualZonePainter old) =>
      old.foodRect != foodRect || old.refRect != refRect;
}

// ── Zone corner brackets ──────────────────────────────────────────────────────

class _ZoneBrackets extends StatelessWidget {
  final Rect rect;
  final Color color;

  const _ZoneBrackets({required this.rect, required this.color});

  @override
  Widget build(BuildContext context) {
    const size = 20.0;
    const thickness = 2.5;

    return Stack(
      children: [
        // Top-left
        Positioned(
          left: rect.left,
          top: rect.top,
          child: _Bracket(size: size, thickness: thickness, color: color, corner: _BracketCorner.topLeft),
        ),
        // Top-right
        Positioned(
          left: rect.right - size,
          top: rect.top,
          child: _Bracket(size: size, thickness: thickness, color: color, corner: _BracketCorner.topRight),
        ),
        // Bottom-left
        Positioned(
          left: rect.left,
          top: rect.bottom - size,
          child: _Bracket(size: size, thickness: thickness, color: color, corner: _BracketCorner.bottomLeft),
        ),
        // Bottom-right
        Positioned(
          left: rect.right - size,
          top: rect.bottom - size,
          child: _Bracket(size: size, thickness: thickness, color: color, corner: _BracketCorner.bottomRight),
        ),
      ],
    );
  }
}

enum _BracketCorner { topLeft, topRight, bottomLeft, bottomRight }

class _Bracket extends StatelessWidget {
  final double size;
  final double thickness;
  final Color color;
  final _BracketCorner corner;

  const _Bracket({
    required this.size,
    required this.thickness,
    required this.color,
    required this.corner,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _BracketPainter(color: color, thickness: thickness, corner: corner),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final _BracketCorner corner;

  _BracketPainter({required this.color, required this.thickness, required this.corner});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    switch (corner) {
      case _BracketCorner.topLeft:
        canvas.drawLine(Offset(0, h), Offset.zero, paint);
        canvas.drawLine(Offset.zero, Offset(w, 0), paint);
      case _BracketCorner.topRight:
        canvas.drawLine(Offset.zero, Offset(w, 0), paint);
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
      case _BracketCorner.bottomLeft:
        canvas.drawLine(Offset.zero, Offset(0, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
      case _BracketCorner.bottomRight:
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
    }
  }

  @override
  bool shouldRepaint(_BracketPainter old) => false;
}

// ── Bottom Controls ───────────────────────────────────────────────────────────

class _BottomControls extends StatelessWidget {
  final ReferenceObject selectedReference;
  final bool showCustomInput;
  final TextEditingController customSizeCtrl;
  final ValueChanged<ReferenceObject> onReferenceChanged;
  final VoidCallback onCustomTap;
  final VoidCallback? onCapture;

  const _BottomControls({
    required this.selectedReference,
    required this.showCustomInput,
    required this.customSizeCtrl,
    required this.onReferenceChanged,
    required this.onCustomTap,
    required this.onCapture,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          color: Colors.black.withValues(alpha: 0.45),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Helper text
              Text(
                'Place a coin or credit card next to your food',
                style: AppTypography.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.75),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // Reference selector chips
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    ...ReferenceObject.values.map((ref) {
                      final isSelected = ref == selectedReference;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => onReferenceChanged(ref),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.saffron500.withValues(alpha: 0.9)
                                  : Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.saffron300
                                    : Colors.white.withValues(alpha: 0.3),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              ref.displayLabel,
                              style: AppTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    // Custom chip
                    GestureDetector(
                      onTap: onCustomTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: showCustomInput
                              ? AppColors.saffron500.withValues(alpha: 0.9)
                              : Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: showCustomInput
                                ? AppColors.saffron300
                                : Colors.white.withValues(alpha: 0.3),
                            width: showCustomInput ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          '\u{1F4CF} Custom...',
                          style: AppTypography.labelSm.copyWith(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Custom size input
              if (showCustomInput) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: TextField(
                            controller: customSizeCtrl,
                            style: AppTypography.labelMd.copyWith(color: Colors.white),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              hintText: 'Enter size in mm',
                              hintStyle: AppTypography.bodySm.copyWith(
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'mm',
                        style: AppTypography.labelMd.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Capture button
              GestureDetector(
                onTap: onCapture,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: onCapture != null
                        ? AppColors.saffronGradient
                        : const LinearGradient(
                            colors: [AppColors.neutral400, AppColors.neutral500],
                          ),
                    boxShadow: onCapture != null
                        ? [
                            BoxShadow(
                              color: AppColors.saffron500.withValues(alpha: 0.5),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Processing Step Widget ────────────────────────────────────────────────────

class _ProcessingStep extends StatelessWidget {
  final String label;
  final bool isDone;
  final bool isActive;
  final bool isPending;
  final int index;

  const _ProcessingStep({
    required this.label,
    required this.isDone,
    required this.isActive,
    required this.isPending,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Widget leadingIcon;

    if (isDone) {
      textColor = AppColors.neutral700;
      leadingIcon = const Icon(Icons.check_circle_rounded, color: AppColors.leaf500, size: 18);
    } else if (isActive) {
      textColor = AppColors.neutral900;
      leadingIcon = const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          color: AppColors.saffron500,
          strokeWidth: 2,
        ),
      );
    } else {
      textColor = AppColors.neutral400;
      leadingIcon = Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.neutral300, width: 1.5),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          leadingIcon,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMd.copyWith(
                color: textColor,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    )
        .animate(delay: (index * 100).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.05, end: 0, duration: 300.ms);
  }
}

// ── Results Bottom Sheet ──────────────────────────────────────────────────────

class _ResultsSheet extends StatefulWidget {
  final PortionScanResult result;
  final String mealType;
  final Uint8List? capturedImageBytes;
  final ValueChanged<double> onUseThis;
  final VoidCallback onTryAgain;

  const _ResultsSheet({
    required this.result,
    required this.mealType,
    required this.capturedImageBytes,
    required this.onUseThis,
    required this.onTryAgain,
  });

  @override
  State<_ResultsSheet> createState() => _ResultsSheetState();
}

class _ResultsSheetState extends State<_ResultsSheet> {
  double _weightMultiplier = 1.0;

  double get _adjustedWeight => widget.result.estimatedWeightG * _weightMultiplier;
  double get _adjustedCalories => widget.result.calories * _weightMultiplier;
  double get _adjustedProtein => widget.result.proteinG * _weightMultiplier;
  double get _adjustedCarbs => widget.result.carbsG * _weightMultiplier;
  double get _adjustedFat => widget.result.fatG * _weightMultiplier;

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

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final confidenceColor = _confidenceColor(result.confidence);

    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollCtrl,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 24,
            ),
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 6),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.neutral200,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Food name header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Identified food',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.neutral400,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(result.foodName, style: AppTypography.headingLg),
                          if (result.alternatives.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Could also be: ${result.alternatives.join(', ')}',
                              style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text('\u{1F37D}\uFE0F', style: TextStyle(fontSize: 36)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Weight pill
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.saffronGradient,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.saffron500.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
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
                          fontSize: 44,
                          letterSpacing: -1.5,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 4),
                        child: Text(
                          'g',
                          style: AppTypography.headingLg.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .scale(begin: const Offset(0.85, 0.85), duration: 400.ms, curve: Curves.easeOut),
              ),

              const SizedBox(height: 16),

              // Confidence bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _confidenceLabel(result.confidence),
                          style: AppTypography.labelSm.copyWith(color: confidenceColor),
                        ),
                        Text(
                          '${(result.confidence * 100).toStringAsFixed(0)}%',
                          style: AppTypography.labelSm.copyWith(
                            color: confidenceColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: result.confidence,
                        backgroundColor: AppColors.neutral100,
                        valueColor: AlwaysStoppedAnimation<Color>(confidenceColor),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Reasoning chip
              if (result.reasoning.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.neutral50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.neutral100),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('\u{1F9EE}', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            result.reasoning,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.neutral600,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Macro breakdown card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.saffron50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.saffron100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated nutrition for ${_adjustedWeight.toStringAsFixed(0)}g',
                        style: AppTypography.labelMd.copyWith(color: AppColors.neutral600),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _MacroCell(
                            label: 'kcal',
                            value: _adjustedCalories.toStringAsFixed(0),
                            color: AppColors.saffron500,
                            bg: AppColors.saffron100,
                          ),
                          _MacroCell(
                            label: 'protein',
                            value: '${_adjustedProtein.toStringAsFixed(1)}g',
                            color: AppColors.leaf500,
                            bg: AppColors.leaf100,
                          ),
                          _MacroCell(
                            label: 'carbs',
                            value: '${_adjustedCarbs.toStringAsFixed(1)}g',
                            color: AppColors.info500,
                            bg: AppColors.info100,
                          ),
                          _MacroCell(
                            label: 'fat',
                            value: '${_adjustedFat.toStringAsFixed(1)}g',
                            color: AppColors.turmeric500,
                            bg: AppColors.turmeric100,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Weight adjust slider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Adjust weight', style: AppTypography.labelMd),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.saffron100,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_adjustedWeight.toStringAsFixed(0)}g',
                            style: AppTypography.labelSm.copyWith(color: AppColors.saffron600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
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
                          setState(() => _weightMultiplier = v);
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(widget.result.estimatedWeightG * 0.5).toStringAsFixed(0)}g',
                          style: AppTypography.labelSm.copyWith(color: AppColors.neutral400),
                        ),
                        Text(
                          '${(widget.result.estimatedWeightG * 1.5).toStringAsFixed(0)}g',
                          style: AppTypography.labelSm.copyWith(color: AppColors.neutral400),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    ThaliButton(
                      label: '\u2713 Use this (${_adjustedWeight.toStringAsFixed(0)}g)',
                      onTap: () => widget.onUseThis(_adjustedWeight),
                    ),
                    const SizedBox(height: 10),
                    ThaliButton(
                      label: '\u21BA Try again',
                      variant: ThaliButtonVariant.secondary,
                      onTap: widget.onTryAgain,
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            .animate()
            .slideY(begin: 0.25, end: 0, duration: 380.ms, curve: Curves.easeOut)
            .fadeIn(duration: 380.ms);
      },
    );
  }
}

class _MacroCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _MacroCell({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.numericMd.copyWith(color: color, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.labelSm.copyWith(color: color.withValues(alpha: 0.75), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// ── Permission Denied View ────────────────────────────────────────────────────

class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onGrant;

  const _PermissionDeniedView({required this.onGrant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.saffron50,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.camera_alt_rounded, size: 38, color: AppColors.saffron500),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Camera access needed',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'The Portion Scanner needs camera access to photograph your food and estimate its weight using a reference object.',
                style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              ThaliButton(
                label: 'Grant Camera Access',
                onTap: onGrant,
              ),
              const SizedBox(height: 12),
              ThaliButton(
                label: 'Go Back',
                variant: ThaliButtonVariant.ghost,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── No Camera View ────────────────────────────────────────────────────────────

class _NoCameraView extends StatelessWidget {
  final VoidCallback onBack;

  const _NoCameraView({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.neutral50,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.no_photography_rounded, size: 38, color: AppColors.neutral400),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Camera not available',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'This device does not have a camera available for the Portion Scanner.',
                style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              ThaliButton(
                label: 'Go Back',
                onTap: onBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
