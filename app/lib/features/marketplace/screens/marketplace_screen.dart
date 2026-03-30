import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final dietitiansProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final res = await sp
      .from('dietitians')
      .select('*, dietitian_reviews(score)')
      .eq('is_active', true)
      .order('rating', ascending: false)
      .limit(50);
  return List<Map<String, dynamic>>.from(res);
});

final myBookingsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return [];
  final res = await sp
      .from('bookings')
      .select('*, dietitians(name, speciality, photo_url)')
      .eq('user_id', uid)
      .order('slot_time', ascending: false)
      .limit(20);
  return List<Map<String, dynamic>>.from(res);
});

// ── Screen ───────────────────────────────────────────────────────────────────

class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String _specialityFilter = 'All';

  static const _specialities = [
    'All', 'Weight Loss', 'Diabetes', 'PCOD', 'Sports Nutrition',
    'Prenatal', 'Child Nutrition', 'Ayurveda', 'Clinical',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _bookConsultation(Map<String, dynamic> dietitian) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Book Consultation', style: AppTypography.headingMd),
            const SizedBox(height: 8),
            Text('with ${dietitian['name']}', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral600)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.saffron50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('\u{20B9}${dietitian['price_inr'] ?? 500} per session', style: AppTypography.labelLg.copyWith(color: AppColors.saffron500)),
                  const SizedBox(height: 4),
                  Text('30-min video call \u{2022} ${dietitian['speciality'] ?? 'General'}', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffron500,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Confirm Booking', style: AppTypography.labelMd.copyWith(color: Colors.white)),
              ),
            ),
            SizedBox(height: MediaQuery.of(ctx).padding.bottom + 8),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      await sp.from('bookings').insert({
        'user_id': sp.auth.currentUser!.id,
        'dietitian_id': dietitian['id'],
        'slot_time': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
        'status': 'pending',
      });
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed! You\'ll receive details soon.')),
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Dietitian Marketplace', style: AppTypography.headingMd),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.saffron500,
          unselectedLabelColor: AppColors.neutral400,
          indicatorColor: AppColors.saffron500,
          tabs: const [
            Tab(text: 'Browse'),
            Tab(text: 'My Bookings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildBrowseTab(),
          _buildBookingsTab(),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    final dietitiansAsync = ref.watch(dietitiansProvider);

    return Column(
      children: [
        // Filter chips
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: _specialities.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final sp = _specialities[i];
              final selected = sp == _specialityFilter;
              return ChoiceChip(
                label: Text(sp, style: const TextStyle(fontSize: 12)),
                selected: selected,
                selectedColor: AppColors.saffron400.withValues(alpha: 0.2),
                onSelected: (_) => setState(() => _specialityFilter = sp),
              );
            },
          ),
        ),
        Expanded(
          child: dietitiansAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (dietitians) {
              final filtered = _specialityFilter == 'All'
                  ? dietitians
                  : dietitians.where((d) =>
                      (d['speciality'] as String? ?? '').toLowerCase().contains(_specialityFilter.toLowerCase())
                    ).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('\u{1F468}\u{200D}\u{2695}\u{FE0F}', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text('No dietitians found', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _DietitianCard(
                  dietitian: filtered[i],
                  onBook: () => _bookConsultation(filtered[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookingsTab() {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return bookingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (bookings) {
        if (bookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('\u{1F4C5}', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text('No bookings yet', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final b = bookings[i];
            final dietitian = b['dietitians'] as Map<String, dynamic>? ?? {};
            final status = b['status'] as String? ?? 'pending';
            final slotTime = DateTime.tryParse(b['slot_time'] ?? '');
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral200),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.saffron100,
                    child: Text(
                      (dietitian['name'] as String? ?? '?')[0],
                      style: AppTypography.labelLg.copyWith(color: AppColors.saffron500),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dietitian['name'] as String? ?? 'Dietitian', style: AppTypography.labelMd),
                        Text(
                          slotTime != null
                              ? '${slotTime.day}/${slotTime.month} at ${slotTime.hour}:${slotTime.minute.toString().padLeft(2, '0')}'
                              : 'TBD',
                          style: AppTypography.bodySm.copyWith(color: AppColors.neutral500),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: status == 'confirmed'
                          ? AppColors.leaf500.withValues(alpha: 0.1)
                          : AppColors.warning500.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status[0].toUpperCase() + status.substring(1),
                      style: AppTypography.bodySm.copyWith(
                        color: status == 'confirmed' ? AppColors.leaf500 : AppColors.warning500,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _DietitianCard extends StatelessWidget {
  final Map<String, dynamic> dietitian;
  final VoidCallback onBook;
  const _DietitianCard({required this.dietitian, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final name = dietitian['name'] as String? ?? 'Dr. Unknown';
    final speciality = dietitian['speciality'] as String? ?? 'General';
    final city = dietitian['city'] as String? ?? '';
    final rating = (dietitian['rating'] as num?)?.toDouble() ?? 0;
    final experience = dietitian['experience_years'] as int? ?? 0;
    final price = dietitian['price_inr'] as int? ?? 500;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.neutral200),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.saffron100,
                child: Text(name[0], style: AppTypography.headingMd.copyWith(color: AppColors.saffron500)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTypography.labelLg),
                    Text('$speciality \u{2022} $city', style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
                  ],
                ),
              ),
              Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppColors.turmeric500, size: 16),
                      Text(' ${rating.toStringAsFixed(1)}', style: AppTypography.labelMd.copyWith(color: AppColors.turmeric500)),
                    ],
                  ),
                  Text('$experience yrs', style: AppTypography.bodySm.copyWith(color: AppColors.neutral400, fontSize: 10)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('\u{20B9}$price / session', style: AppTypography.labelMd.copyWith(color: AppColors.leaf600)),
              const Spacer(),
              FilledButton(
                onPressed: onBook,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffron500,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('Book', style: AppTypography.labelMd.copyWith(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
