import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final communityRecipesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final res = await sp
      .from('community_recipes')
      .select('*, recipe_ratings(score)')
      .order('created_at', ascending: false)
      .limit(50);
  return List<Map<String, dynamic>>.from(res);
});

final savedRecipesProvider =
    FutureProvider.autoDispose<Set<String>>((ref) async {
  final sp = ref.watch(supabaseProvider);
  final uid = sp.auth.currentUser?.id;
  if (uid == null) return {};
  final res = await sp
      .from('saved_recipes')
      .select('recipe_id')
      .eq('user_id', uid);
  return (res as List).map((r) => r['recipe_id'] as String).toSet();
});

// ── Screen ───────────────────────────────────────────────────────────────────

class CommunityRecipesScreen extends ConsumerStatefulWidget {
  const CommunityRecipesScreen({super.key});

  @override
  ConsumerState<CommunityRecipesScreen> createState() => _CommunityRecipesScreenState();
}

class _CommunityRecipesScreenState extends ConsumerState<CommunityRecipesScreen> {
  String _selectedTag = 'All';

  static const _tags = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack', 'Vegan', 'High Protein', 'Low Cal', 'Festival'];

  Future<void> _toggleSave(String recipeId) async {
    HapticFeedback.lightImpact();
    final sp = ref.read(supabaseProvider);
    final uid = sp.auth.currentUser!.id;
    final saved = ref.read(savedRecipesProvider).value ?? {};
    try {
      if (saved.contains(recipeId)) {
        await sp.from('saved_recipes').delete().eq('user_id', uid).eq('recipe_id', recipeId);
      } else {
        await sp.from('saved_recipes').insert({'user_id': uid, 'recipe_id': recipeId});
      }
      ref.invalidate(savedRecipesProvider);
    } catch (_) {}
  }

  Future<void> _rateRecipe(String recipeId) async {
    int rating = 3;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Rate Recipe'),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              return IconButton(
                icon: Icon(
                  i < rating ? Icons.star : Icons.star_border,
                  color: AppColors.turmeric500,
                  size: 32,
                ),
                onPressed: () => setS(() => rating = i + 1),
              );
            }),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, rating),
              style: FilledButton.styleFrom(backgroundColor: AppColors.saffron500),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    HapticFeedback.mediumImpact();
    try {
      final sp = ref.read(supabaseProvider);
      await sp.from('recipe_ratings').upsert({
        'user_id': sp.auth.currentUser!.id,
        'recipe_id': recipeId,
        'score': result,
      });
      ref.invalidate(communityRecipesProvider);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(communityRecipesProvider);
    final savedAsync = ref.watch(savedRecipesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Community Recipes', style: AppTypography.headingMd),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Tags
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tags.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final tag = _tags[i];
                final selected = tag == _selectedTag;
                return ChoiceChip(
                  label: Text(tag),
                  selected: selected,
                  selectedColor: AppColors.leaf500.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedTag = tag),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: recipesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (recipes) {
                final saved = savedAsync.value ?? {};
                final filtered = _selectedTag == 'All'
                    ? recipes
                    : recipes.where((r) {
                        final tags = (r['tags'] as List?)?.cast<String>() ?? [];
                        return tags.any((t) => t.toLowerCase() == _selectedTag.toLowerCase());
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('\u{1F372}', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text('No recipes yet', style: AppTypography.bodyMd.copyWith(color: AppColors.neutral400)),
                        const SizedBox(height: 4),
                        Text('Be the first to share!', style: AppTypography.bodySm.copyWith(color: AppColors.neutral300)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final r = filtered[i];
                    final id = r['id'] as String;
                    final name = r['name'] as String? ?? 'Untitled';
                    final description = r['description'] as String? ?? '';
                    final author = r['author_name'] as String? ?? 'Anonymous';
                    final tags = (r['tags'] as List?)?.cast<String>() ?? [];
                    final ratings = (r['recipe_ratings'] as List?) ?? [];
                    final avgRating = ratings.isEmpty
                        ? 0.0
                        : ratings.fold<double>(0, (s, x) => s + ((x as Map)['score'] as num).toDouble()) / ratings.length;
                    final isSaved = saved.contains(id);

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
                              Expanded(
                                child: Text(name, style: AppTypography.labelLg, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              GestureDetector(
                                onTap: () => _toggleSave(id),
                                child: Icon(
                                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                                  color: isSaved ? AppColors.saffron500 : AppColors.neutral400,
                                ),
                              ),
                            ],
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(description, style: AppTypography.bodySm.copyWith(color: AppColors.neutral600), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('\u{1F468}\u{200D}\u{1F373} $author', style: AppTypography.bodySm.copyWith(color: AppColors.neutral400)),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _rateRecipe(id),
                                child: Row(
                                  children: [
                                    Icon(Icons.star, color: AppColors.turmeric500, size: 16),
                                    const SizedBox(width: 2),
                                    Text(
                                      avgRating > 0 ? avgRating.toStringAsFixed(1) : 'Rate',
                                      style: AppTypography.bodySm.copyWith(color: AppColors.turmeric500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (tags.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: tags.take(4).map((t) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.leaf500.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(t, style: AppTypography.bodySm.copyWith(color: AppColors.leaf600, fontSize: 10)),
                              )).toList(),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
