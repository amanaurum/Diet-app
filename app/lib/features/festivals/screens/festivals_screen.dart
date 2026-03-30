import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';

// ── Festival Data ─────────────────────────────────────────────────────────────

class _Festival {
  final String name;
  final String emoji;
  final DateTime date;
  final String region;
  final String tagline;
  final List<_FestivalFood> foods;
  final String calorieTip;
  final String bufferTip;
  final Color color;

  const _Festival({
    required this.name, required this.emoji, required this.date,
    required this.region, required this.tagline, required this.foods,
    required this.calorieTip, required this.bufferTip, required this.color,
  });

  bool get isPast => date.isBefore(DateTime.now());
  Duration get daysUntil => date.difference(DateTime.now());
}

class _FestivalFood {
  final String emoji;
  final String name;
  final int kcal;
  final String portion;
  final String tip;
  const _FestivalFood(this.emoji, this.name, this.kcal, this.portion, this.tip);
}

final _festivals2026 = <_Festival>[
  _Festival(
    name: 'Makar Sankranti', emoji: '🪁', date: DateTime(2026, 1, 14),
    region: 'Pan India', tagline: 'Festival of harvest & kite flying',
    color: AppColors.turmeric500,
    calorieTip: 'Watch out for til-gur laddoos — 1 laddoo ≈ 85 kcal. Enjoy 2 and skip the third.',
    bufferTip: 'Save 150 kcal/day for 3 days before.',
    foods: [
      _FestivalFood('🍬', 'Til-Gur Laddoo', 85, '1 piece (25g)', 'High in calcium and iron from sesame. Limit to 2.'),
      _FestivalFood('🍚', 'Khichdi', 210, '1 katori (200g)', 'Wholesome protein + carb combo. Great choice!'),
      _FestivalFood('🥜', 'Roasted Peanuts', 165, '30g handful', 'Healthy fat + protein. Fine as snack.'),
      _FestivalFood('🍯', 'Til Chikki', 120, '1 piece (30g)', 'High sugar. Better than sweets though.'),
    ],
  ),
  _Festival(
    name: 'Holi', emoji: '🎨', date: DateTime(2026, 3, 1),
    region: 'North India', tagline: 'Festival of colors',
    color: const Color(0xFFE91E63),
    calorieTip: 'Thandai (with bhang) can be 400+ kcal per glass. Plain thandai is ~180 kcal.',
    bufferTip: 'Save 300 kcal/day for 2 days before. Post-Holi: light khichdi for dinner.',
    foods: [
      _FestivalFood('🥛', 'Thandai (plain)', 180, '1 glass (250ml)', 'Rich in nuts. Skip the bhang version if tracking.'),
      _FestivalFood('🍩', 'Gujiya', 185, '1 piece (60g)', 'Deep fried. Limit to 2 max.'),
      _FestivalFood('🟡', 'Malpua', 220, '2 pieces', 'Sugar-soaked. Have with reduced lunch.'),
      _FestivalFood('🥗', 'Dahi Bhalle', 175, '2 pieces', 'Cooling and protein-rich. Best choice!'),
      _FestivalFood('🍲', 'Puran Poli', 165, '1 roti', 'Sweet flatbread. Count as dessert + carb.'),
    ],
  ),
  _Festival(
    name: 'Navratri', emoji: '🕉️', date: DateTime(2026, 4, 2),
    region: 'North/West India', tagline: '9 nights of fasting & celebration',
    color: AppColors.saffron500,
    calorieTip: 'Sabudana khichdi is calorie-dense (300+ kcal). Balance with fruits and buttermilk.',
    bufferTip: 'Fasting doesn\'t mean low calorie — sabudana + ghee adds up fast.',
    foods: [
      _FestivalFood('⚪', 'Sabudana Khichdi', 310, '1 katori (200g)', 'High carbs + fat. Good energy but dense.'),
      _FestivalFood('🥜', 'Kuttu Paratha', 195, '1 paratha (70g)', 'Buckwheat — higher protein than maida. Good choice.'),
      _FestivalFood('🍌', 'Banana', 90, '1 medium', 'Quick energy. 2 a day is fine.'),
      _FestivalFood('🥛', 'Lassi (no sugar)', 120, '1 glass', 'Protein + probiotics. Best Navratri drink.'),
      _FestivalFood('🥔', 'Aloo Sabzi (sendha namak)', 145, '1 katori', 'Comforting. Avoid excess ghee.'),
      _FestivalFood('🫙', 'Makhana (foxnuts)', 106, '30g', 'Low calorie, high protein snack. Ideal.'),
    ],
  ),
  _Festival(
    name: 'Eid-ul-Fitr', emoji: '🌙', date: DateTime(2026, 3, 31),
    region: 'Pan India', tagline: 'End of Ramadan — feast of celebration',
    color: const Color(0xFF1B5E20),
    calorieTip: 'Biryani + seviyan + sheer khurma = 1200+ kcal in one sitting. Pace yourself.',
    bufferTip: 'After 30 days of fasting, stomach is smaller. Eat slowly, stop at 80% full.',
    foods: [
      _FestivalFood('🍖', 'Biryani (mutton)', 420, '1 plate (300g)', 'High protein but also high fat. 1 plate is enough.'),
      _FestivalFood('🍮', 'Seviyan Kheer', 285, '1 katori', 'High sugar. Have a small portion.'),
      _FestivalFood('🥛', 'Sheer Khurma', 310, '1 cup', 'Dates + milk + ghee. Festive but calorie-rich.'),
      _FestivalFood('🥩', 'Kebabs', 230, '4 pieces', 'High protein. Grilled > fried version.'),
      _FestivalFood('🫓', 'Naan / Kulcha', 260, '2 pieces', 'Refined flour. Limit to 2 if having biryani too.'),
    ],
  ),
  _Festival(
    name: 'Onam', emoji: '🌸', date: DateTime(2026, 8, 27),
    region: 'Kerala', tagline: 'Kerala harvest festival — Grand Sadhya',
    color: AppColors.leaf500,
    calorieTip: 'Onam Sadhya (26 dishes) averages 1,200-1,500 kcal in one sitting. It\'s one day — enjoy guilt-free!',
    bufferTip: 'Walk 30 min after the Sadhya. Have a light breakfast that day.',
    foods: [
      _FestivalFood('🍚', 'Sadhya Plate', 1200, 'Full Sadhya', 'Once a year celebration. Enjoy mindfully.'),
      _FestivalFood('🥥', 'Avial', 145, '1 katori', 'Vegetables in coconut — nutrient dense!'),
      _FestivalFood('🍮', 'Payasam', 280, '1 cup', 'Rich in sugar + ghee. One serving is fine.'),
      _FestivalFood('🍌', 'Banana Chips', 325, '50g', 'Deep fried. Easy to overeat.'),
    ],
  ),
  _Festival(
    name: 'Diwali', emoji: '🪔', date: DateTime(2026, 10, 19),
    region: 'Pan India', tagline: 'Festival of lights — and sweets!',
    color: AppColors.turmeric400,
    calorieTip: 'Average Indian consumes 1,000+ extra kcal across 5 days of Diwali. Plan ahead.',
    bufferTip: 'Save 200 kcal/day for 5 days before Diwali. Choose dry sweets over milk-based.',
    foods: [
      _FestivalFood('🍬', 'Kaju Katli', 88, '1 piece (20g)', 'Cashew-based. High fat but better than most. Limit to 3.'),
      _FestivalFood('🟤', 'Gulab Jamun', 150, '1 piece (50g)', 'Deep fried + sugar syrup. 2 max.'),
      _FestivalFood('🟡', 'Besan Laddoo', 115, '1 piece (35g)', 'Better protein profile. 2 is reasonable.'),
      _FestivalFood('🍮', 'Rasgulla', 105, '1 piece (70g)', 'Low fat, high sugar. Lighter choice.'),
      _FestivalFood('🥜', 'Dry Fruit Mix', 160, '30g', 'Nutrient-dense. Best Diwali snack.'),
      _FestivalFood('🍫', 'Chocolate Mithai', 130, '1 piece', 'Portion control easier than traditional sweets.'),
    ],
  ),
  _Festival(
    name: 'Christmas', emoji: '🎄', date: DateTime(2026, 12, 25),
    region: 'Pan India (Christian communities)', tagline: 'Joyful feast with family',
    color: const Color(0xFFC62828),
    calorieTip: 'Christmas cake (plum cake) is 400+ kcal per 100g. 1 slice is 200-250 kcal.',
    bufferTip: 'Balance a rich Christmas lunch with a very light dinner.',
    foods: [
      _FestivalFood('🎂', 'Plum Cake', 215, '1 slice (55g)', 'High sugar + dry fruits. Festive, 1 slice is fine.'),
      _FestivalFood('🍖', 'Roast Chicken', 335, '1 leg piece (200g)', 'High protein. Remove skin to save 80 kcal.'),
      _FestivalFood('🍷', 'Wine (red)', 125, '150ml glass', 'Moderate alcohol. 1-2 glasses max.'),
      _FestivalFood('🍪', 'Coconut Cookies', 65, '1 piece', 'Light Kerala-style. Best sweet choice.'),
    ],
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class FestivalsScreen extends ConsumerWidget {
  const FestivalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = _festivals2026.where((f) => !f.isPast).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final past = _festivals2026.where((f) => f.isPast).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Festival Guide', style: AppTypography.headingLg),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.neutral100),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Next festival banner
          if (upcoming.isNotEmpty) _NextFestivalBanner(festival: upcoming.first),
          if (upcoming.isNotEmpty) const SizedBox(height: 24),

          if (upcoming.length > 1) ...[
            Text('Upcoming', style: AppTypography.headingMd),
            const SizedBox(height: 12),
            ...upcoming.skip(1).map((f) => _FestivalCard(festival: f)),
            const SizedBox(height: 24),
          ],

          if (past.isNotEmpty) ...[
            Text('Past Festivals', style: AppTypography.headingMd),
            const SizedBox(height: 12),
            ...past.map((f) => _FestivalCard(festival: f, isPast: true)),
          ],
        ],
      ),
    );
  }
}

// ── Next Festival Banner ──────────────────────────────────────────────────────

class _NextFestivalBanner extends StatelessWidget {
  final _Festival festival;
  const _NextFestivalBanner({required this.festival});

  @override
  Widget build(BuildContext context) {
    final days = festival.daysUntil.inDays;
    final daysLabel = days == 0 ? 'Today!' : days == 1 ? 'Tomorrow' : 'in $days days';

    return GestureDetector(
      onTap: () => _showFestivalDetail(context, festival),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [festival.color.withValues(alpha: 0.15), festival.color.withValues(alpha: 0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: festival.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(festival.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: festival.color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text('Next up — $daysLabel',
                      style: AppTypography.labelSm.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(height: 8),
                  Text(festival.name, style: AppTypography.headingMd),
                  Text(festival.tagline, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
                  const SizedBox(height: 8),
                  Text(festival.bufferTip,
                    style: AppTypography.bodySm.copyWith(color: AppColors.neutral600),
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: festival.color),
          ],
        ),
      ),
    );
  }
}

// ── Festival Card ─────────────────────────────────────────────────────────────

class _FestivalCard extends StatelessWidget {
  final _Festival festival;
  final bool isPast;
  const _FestivalCard({required this.festival, this.isPast = false});

  @override
  Widget build(BuildContext context) {
    final d = festival.date;
    final dateStr = '${d.day} ${_month(d.month)}';

    return GestureDetector(
      onTap: () => _showFestivalDetail(context, festival),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isPast ? AppColors.neutral50 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isPast ? AppColors.neutral100 : festival.color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Text(festival.emoji, style: TextStyle(fontSize: 32, color: isPast ? null : null)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(festival.name, style: AppTypography.labelMd.copyWith(
                    color: isPast ? AppColors.neutral400 : AppColors.neutral800,
                  )),
                  Text(festival.tagline, style: AppTypography.bodySm.copyWith(color: AppColors.neutral400)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(dateStr, style: AppTypography.labelSm.copyWith(
                  color: isPast ? AppColors.neutral300 : festival.color,
                )),
                Text('${festival.foods.length} foods', style: AppTypography.bodySm.copyWith(color: AppColors.neutral400)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _month(int m) => const ['', 'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m];
}

// ── Festival Detail Sheet ─────────────────────────────────────────────────────

void _showFestivalDetail(BuildContext context, _Festival festival) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, ctrl) => _FestivalDetailSheet(festival: festival, scrollController: ctrl),
    ),
  );
}

class _FestivalDetailSheet extends StatelessWidget {
  final _Festival festival;
  final ScrollController scrollController;
  const _FestivalDetailSheet({required this.festival, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView(
        controller: scrollController,
        children: [
          const SizedBox(height: 12),
          Center(child: Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.neutral200, borderRadius: BorderRadius.circular(2)),
          )),
          const SizedBox(height: 20),
          Row(children: [
            Text(festival.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(festival.name, style: AppTypography.headingLg),
                Text(festival.region, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
              ],
            )),
          ]),
          const SizedBox(height: 16),
          // Calorie tip card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: festival.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: festival.color.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💡', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text(festival.calorieTip, style: AppTypography.bodyMd)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Buffer tip card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.leaf50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.leaf100),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📅', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text(festival.bufferTip, style: AppTypography.bodyMd)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Festival Food Guide', style: AppTypography.headingMd),
          const SizedBox(height: 12),
          ...festival.foods.map((food) => _FoodRow(food: food, color: festival.color)),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _FoodRow extends StatelessWidget {
  final _FestivalFood food;
  final Color color;
  const _FoodRow({required this.food, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(food.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, style: AppTypography.labelMd),
                  Text(food.portion, style: AppTypography.bodySm.copyWith(color: AppColors.neutral400)),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text('${food.kcal} kcal',
                  style: AppTypography.labelSm.copyWith(color: color, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('💬', style: TextStyle(fontSize: 13)),
              const SizedBox(width: 6),
              Expanded(child: Text(food.tip,
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral600))),
            ],
          ),
        ],
      ),
    );
  }
}
