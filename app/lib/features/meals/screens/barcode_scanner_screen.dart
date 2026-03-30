import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:dio/dio.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/env.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../../../shared/widgets/thali_button.dart';

// ── Barcode product model ─────────────────────────────────────────────────────

class BarcodeProduct {
  final String name;
  final String? brand;
  final String source; // 'open_food_facts' or 'ai_estimate'
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final String? servingSize;
  final String? imageUrl;

  const BarcodeProduct({
    required this.name,
    this.brand,
    required this.source,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g = 0,
    this.servingSize,
    this.imageUrl,
  });

  factory BarcodeProduct.fromJson(Map<String, dynamic> json) {
    final nutriments = json['nutriments'] as Map<String, dynamic>? ?? {};
    return BarcodeProduct(
      name: json['product_name'] as String? ??
          json['name'] as String? ??
          'Unknown Product',
      brand: json['brands'] as String? ?? json['brand'] as String?,
      source: json['source'] as String? ?? 'open_food_facts',
      caloriesPer100g: _toDouble(
          nutriments['energy-kcal_100g'] ??
              nutriments['calories_per_100g'] ??
              json['calories_per_100g'] ??
              0),
      proteinPer100g: _toDouble(
          nutriments['proteins_100g'] ??
              nutriments['protein_per_100g'] ??
              json['protein_per_100g'] ??
              0),
      carbsPer100g: _toDouble(
          nutriments['carbohydrates_100g'] ??
              nutriments['carbs_per_100g'] ??
              json['carbs_per_100g'] ??
              0),
      fatPer100g: _toDouble(
          nutriments['fat_100g'] ??
              nutriments['fat_per_100g'] ??
              json['fat_per_100g'] ??
              0),
      fiberPer100g: _toDouble(
          nutriments['fiber_100g'] ??
              nutriments['fiber_per_100g'] ??
              json['fiber_per_100g'] ??
              0),
      servingSize: json['serving_size'] as String? ??
          json['serving_quantity']?.toString(),
      imageUrl: json['image_url'] as String? ??
          json['image_front_url'] as String?,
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

// ── Barcode Scanner Screen ────────────────────────────────────────────────────

class BarcodeScannerScreen extends ConsumerStatefulWidget {
  final String mealType;

  const BarcodeScannerScreen({super.key, required this.mealType});

  @override
  ConsumerState<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerCtrl = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _isProcessing = false;
  bool _isFetching = false;

  // Scanning line animation
  late final AnimationController _scanLineCtrl;
  late final Animation<double> _scanLineAnim;

  @override
  void initState() {
    super.initState();
    _scanLineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scanLineAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scanLineCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scannerCtrl.dispose();
    _scanLineCtrl.dispose();
    super.dispose();
  }

  // ── Barcode detected ──────────────────────────────────────────────────────

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final rawValue = capture.barcodes.firstOrNull?.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() => _isProcessing = true);
    await _scannerCtrl.stop();
    HapticFeedback.mediumImpact();

    setState(() => _isFetching = true);

    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
      ));

      final response =
          await dio.get('${Env.backendUrl}/barcode/$rawValue');
      final data = response.data as Map<String, dynamic>;

      if (!mounted) return;

      setState(() => _isFetching = false);

      final product = BarcodeProduct.fromJson(data);
      await _showProductSheet(product);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isFetching = false);

      final statusCode = e.response?.statusCode;
      if (statusCode == 404) {
        _showNotFoundSheet();
      } else {
        _showNotFoundSheet(errorMessage: 'Could not reach the server. Please check your connection.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isFetching = false);
      _showNotFoundSheet(errorMessage: 'Something went wrong. Please try again.');
    }
  }

  // ── Product result bottom sheet ───────────────────────────────────────────

  Future<void> _showProductSheet(BarcodeProduct product) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProductBottomSheet(
        product: product,
        mealType: widget.mealType,
        onAddToMeal: (mealType) => _addToMeal(ctx, product, mealType),
      ),
    );

    // If dismissed without adding, resume scanner
    if (mounted && !_isProcessing) {
      _resumeScanner();
    }
  }

  // ── Not found bottom sheet ────────────────────────────────────────────────

  void _showNotFoundSheet({String? errorMessage}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotFoundSheet(
        message: errorMessage,
        onSearchManually: () {
          Navigator.pop(context); // close sheet
          context.pop(); // pop scanner
          context.push(AppRoutes.foodSearch, extra: widget.mealType);
        },
        onScanAgain: () {
          Navigator.pop(context);
          _resumeScanner();
        },
      ),
    );
  }

  void _resumeScanner() {
    setState(() {
      _isProcessing = false;
      _isFetching = false;
    });
    _scannerCtrl.start();
  }

  // ── Log meal to Supabase ──────────────────────────────────────────────────

  Future<void> _addToMeal(
    BuildContext sheetContext,
    BarcodeProduct product,
    String mealType,
  ) async {
    HapticFeedback.lightImpact();
    final authUser = ref.read(authProvider).value;
    if (authUser == null) return;

    final supabase = ref.read(supabaseProvider);

    // Default serving = 100g
    const defaultQty = 100.0;

    await supabase.from('meal_logs').insert({
      'user_id': authUser.id,
      'meal_type': mealType,
      'food_name': product.name,
      'quantity': defaultQty,
      'unit': 'g',
      'calories': product.caloriesPer100g.round(),
      'protein_g': product.proteinPer100g,
      'carbs_g': product.carbsPer100g,
      'fat_g': product.fatPer100g,
      'fiber_g': product.fiberPer100g,
      'logged_at': DateTime.now().toUtc().toIso8601String(),
    });

    ref.invalidate(dailySummaryProvider);

    if (sheetContext.mounted) Navigator.pop(sheetContext);
    if (mounted) context.go(AppRoutes.home);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    const cutoutW = 280.0;
    const cutoutH = 180.0;
    final cutoutTop = (screenSize.height - cutoutH) / 2 - 40;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full-screen camera
          MobileScanner(
            controller: _scannerCtrl,
            onDetect: _onBarcodeDetected,
          ),

          // Dark overlay with cutout
          _ScannerOverlay(
            cutoutWidth: cutoutW,
            cutoutHeight: cutoutH,
            cutoutTopOffset: cutoutTop,
          ),

          // Scanning line inside the cutout
          if (!_isProcessing)
            Positioned(
              left: (screenSize.width - cutoutW) / 2,
              top: cutoutTop,
              width: cutoutW,
              height: cutoutH,
              child: AnimatedBuilder(
                animation: _scanLineAnim,
                builder: (_, __) {
                  return Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _scanLineAnim.value * (cutoutH - 2),
                        child: Container(
                          height: 2,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.saffron400,
                                AppColors.saffron500,
                                AppColors.saffron400,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // Top controls overlay
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.pop();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Scan Barcode',
                    style: AppTypography.headingMd.copyWith(
                      color: Colors.white,
                      shadows: [
                        const Shadow(
                          color: Colors.black54,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Torch toggle
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _scannerCtrl.toggleTorch();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Instructions below cutout
          Positioned(
            left: 0,
            right: 0,
            top: cutoutTop + cutoutH + 24,
            child: Column(
              children: [
                Text(
                  'Align barcode within the frame',
                  style: AppTypography.bodyMd.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Supports EAN-13, UPC-A, QR codes',
                  style: AppTypography.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Loading overlay
          if (_isFetching)
            Container(
              color: Colors.black.withValues(alpha: 0.6),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: AppColors.saffron500,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Looking up product...',
                        style: AppTypography.labelLg,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .scale(begin: const Offset(0.9, 0.9), duration: 200.ms),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Scanner overlay with rectangular cutout ───────────────────────────────────

class _ScannerOverlay extends StatelessWidget {
  final double cutoutWidth;
  final double cutoutHeight;
  final double cutoutTopOffset;

  const _ScannerOverlay({
    required this.cutoutWidth,
    required this.cutoutHeight,
    required this.cutoutTopOffset,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OverlayPainter(
        cutoutWidth: cutoutWidth,
        cutoutHeight: cutoutHeight,
        cutoutTopOffset: cutoutTopOffset,
      ),
      child: SizedBox.expand(
        child: _CornerBrackets(
          cutoutWidth: cutoutWidth,
          cutoutHeight: cutoutHeight,
          cutoutTopOffset: cutoutTopOffset,
        ),
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final double cutoutWidth;
  final double cutoutHeight;
  final double cutoutTopOffset;

  _OverlayPainter({
    required this.cutoutWidth,
    required this.cutoutHeight,
    required this.cutoutTopOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.65);

    final cutoutLeft = (size.width - cutoutWidth) / 2;
    final cutoutRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cutoutLeft, cutoutTopOffset, cutoutWidth, cutoutHeight),
      const Radius.circular(12),
    );

    // Draw dark overlay with hole
    final outerPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()..addRRect(cutoutRect);
    final combined =
        Path.combine(PathOperation.difference, outerPath, cutoutPath);

    canvas.drawPath(combined, paint);
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.cutoutTopOffset != cutoutTopOffset;
}

// ── Corner brackets ───────────────────────────────────────────────────────────

class _CornerBrackets extends StatelessWidget {
  final double cutoutWidth;
  final double cutoutHeight;
  final double cutoutTopOffset;

  const _CornerBrackets({
    required this.cutoutWidth,
    required this.cutoutHeight,
    required this.cutoutTopOffset,
  });

  @override
  Widget build(BuildContext context) {
    final left = (MediaQuery.of(context).size.width - cutoutWidth) / 2;
    const bracketSize = 24.0;
    const bracketThickness = 3.0;
    const bracketColor = AppColors.saffron400;

    return Stack(
      children: [
        // Top-left
        Positioned(
          left: left,
          top: cutoutTopOffset,
          child: const _Bracket(
            size: bracketSize,
            thickness: bracketThickness,
            color: bracketColor,
            corner: _BracketCorner.topLeft,
          ),
        ),
        // Top-right
        Positioned(
          left: left + cutoutWidth - bracketSize,
          top: cutoutTopOffset,
          child: const _Bracket(
            size: bracketSize,
            thickness: bracketThickness,
            color: bracketColor,
            corner: _BracketCorner.topRight,
          ),
        ),
        // Bottom-left
        Positioned(
          left: left,
          top: cutoutTopOffset + cutoutHeight - bracketSize,
          child: const _Bracket(
            size: bracketSize,
            thickness: bracketThickness,
            color: bracketColor,
            corner: _BracketCorner.bottomLeft,
          ),
        ),
        // Bottom-right
        Positioned(
          left: left + cutoutWidth - bracketSize,
          top: cutoutTopOffset + cutoutHeight - bracketSize,
          child: const _Bracket(
            size: bracketSize,
            thickness: bracketThickness,
            color: bracketColor,
            corner: _BracketCorner.bottomRight,
          ),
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
      painter: _BracketPainter(
        color: color,
        thickness: thickness,
        corner: corner,
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final _BracketCorner corner;

  _BracketPainter({
    required this.color,
    required this.thickness,
    required this.corner,
  });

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
        canvas.drawLine(Offset(0, h), const Offset(0, 0), paint);
        canvas.drawLine(const Offset(0, 0), Offset(w, 0), paint);
      case _BracketCorner.topRight:
        canvas.drawLine(const Offset(0, 0), Offset(w, 0), paint);
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
      case _BracketCorner.bottomLeft:
        canvas.drawLine(const Offset(0, 0), Offset(0, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
      case _BracketCorner.bottomRight:
        canvas.drawLine(Offset(w, 0), Offset(w, h), paint);
        canvas.drawLine(Offset(0, h), Offset(w, h), paint);
    }
  }

  @override
  bool shouldRepaint(_BracketPainter old) => false;
}

// ── Product Bottom Sheet ──────────────────────────────────────────────────────

class _ProductBottomSheet extends StatefulWidget {
  final BarcodeProduct product;
  final String mealType;
  final Future<void> Function(String mealType) onAddToMeal;

  const _ProductBottomSheet({
    required this.product,
    required this.mealType,
    required this.onAddToMeal,
  });

  @override
  State<_ProductBottomSheet> createState() => _ProductBottomSheetState();
}

class _ProductBottomSheetState extends State<_ProductBottomSheet> {
  late String _selectedMealType;
  bool _isSaving = false;

  static const _mealTypes = ['Breakfast', 'Lunch', 'Snack', 'Dinner'];

  @override
  void initState() {
    super.initState();
    _selectedMealType = _capitalise(widget.mealType);
  }

  String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

  String _mealTypeKey(String label) => label.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isAiEstimate = product.source == 'ai_estimate';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Product header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: AppTypography.headingMd),
                      if (product.brand != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          product.brand!,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.neutral500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Source badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isAiEstimate
                        ? AppColors.saffron100
                        : AppColors.leaf100,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isAiEstimate
                          ? AppColors.saffron300
                          : AppColors.leaf400,
                    ),
                  ),
                  child: Text(
                    isAiEstimate ? 'AI Estimate' : 'Open Food Facts',
                    style: AppTypography.labelSm.copyWith(
                      color: isAiEstimate
                          ? AppColors.saffron600
                          : AppColors.leaf600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Nutrition per 100g
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nutrition per 100g',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 10),
                _NutritionGrid(product: product),
              ],
            ),
          ),

          // Serving size
          if (product.servingSize != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Icon(
                    Icons.restaurant_menu_rounded,
                    size: 16,
                    color: AppColors.neutral400,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Serving size: ${product.servingSize}',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.neutral100),
          const SizedBox(height: 16),

          // Meal type selector
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Add to meal',
              style: AppTypography.labelMd,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: _mealTypes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final label = _mealTypes[i];
                final isSelected = label == _selectedMealType;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedMealType = label);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.saffron500.withValues(alpha: 0.1)
                          : AppColors.neutral50,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.saffron500
                            : AppColors.neutral200,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.labelMd.copyWith(
                        color: isSelected
                            ? AppColors.saffron600
                            : AppColors.neutral700,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Add button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ThaliButton(
              label: _isSaving
                  ? 'Adding...'
                  : 'Add to $_selectedMealType',
              isLoading: _isSaving,
              onTap: _isSaving
                  ? null
                  : () async {
                      setState(() => _isSaving = true);
                      await widget.onAddToMeal(_mealTypeKey(_selectedMealType));
                    },
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.3, end: 0, duration: 350.ms, curve: Curves.easeOut)
        .fadeIn(duration: 350.ms);
  }
}

// ── Nutrition grid ────────────────────────────────────────────────────────────

class _NutritionGrid extends StatelessWidget {
  final BarcodeProduct product;

  const _NutritionGrid({required this.product});

  @override
  Widget build(BuildContext context) {
    final items = [
      _NutritionItem(
        label: 'Calories',
        value: product.caloriesPer100g.toStringAsFixed(0),
        unit: 'kcal',
        color: AppColors.saffron500,
        bg: AppColors.saffron50,
      ),
      _NutritionItem(
        label: 'Protein',
        value: product.proteinPer100g.toStringAsFixed(1),
        unit: 'g',
        color: AppColors.leaf500,
        bg: AppColors.leaf50,
      ),
      _NutritionItem(
        label: 'Carbs',
        value: product.carbsPer100g.toStringAsFixed(1),
        unit: 'g',
        color: AppColors.info500,
        bg: AppColors.info100,
      ),
      _NutritionItem(
        label: 'Fat',
        value: product.fatPer100g.toStringAsFixed(1),
        unit: 'g',
        color: AppColors.turmeric500,
        bg: AppColors.turmeric100,
      ),
      _NutritionItem(
        label: 'Fiber',
        value: product.fiberPer100g.toStringAsFixed(1),
        unit: 'g',
        color: const Color(0xFF7C3AED),
        bg: const Color(0xFFF5F3FF),
      ),
    ];

    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.75,
      children: items.map((item) => _NutritionCell(item: item)).toList(),
    );
  }
}

class _NutritionItem {
  final String label;
  final String value;
  final String unit;
  final Color color;
  final Color bg;

  const _NutritionItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.bg,
  });
}

class _NutritionCell extends StatelessWidget {
  final _NutritionItem item;

  const _NutritionCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: item.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.value,
            style: AppTypography.numericMd.copyWith(
              color: item.color,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            item.unit,
            style: AppTypography.labelSm.copyWith(
              color: item.color.withValues(alpha: 0.7),
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.neutral600,
              fontSize: 9,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Not found bottom sheet ────────────────────────────────────────────────────

class _NotFoundSheet extends StatelessWidget {
  final String? message;
  final VoidCallback onSearchManually;
  final VoidCallback onScanAgain;

  const _NotFoundSheet({
    this.message,
    required this.onSearchManually,
    required this.onScanAgain,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.neutral100),
            ),
            child: const Center(
              child: Text('\u{1F50D}', style: TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'Product not found in database',
            style: AppTypography.headingMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We couldn\'t find this product. You can search manually or scan a different barcode.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          ThaliButton(
            label: 'Search manually',
            onTap: onSearchManually,
          ),
          const SizedBox(height: 10),
          ThaliButton(
            label: 'Scan again',
            variant: ThaliButtonVariant.secondary,
            onTap: onScanAgain,
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.3, end: 0, duration: 300.ms, curve: Curves.easeOut)
        .fadeIn(duration: 300.ms);
  }
}
