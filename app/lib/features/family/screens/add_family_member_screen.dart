import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../shared/widgets/thali_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/family_member.dart';
import '../providers/family_provider.dart';

// ── Local form state ───────────────────────────────────────────────────────────

class _FormState {
  final String firstName;
  final String emoji;
  final MemberRelation relation;
  final AgeGroup ageGroup;
  final int? ageYears;
  final double weightKg;
  final double heightCm;
  final String goal;
  final String dietPreference;
  final bool isSubmitting;
  final String? errorMessage;

  const _FormState({
    this.firstName = '',
    this.emoji = '👤',
    this.relation = MemberRelation.other,
    this.ageGroup = AgeGroup.adult,
    this.ageYears,
    this.weightKg = 60.0,
    this.heightCm = 165.0,
    this.goal = 'maintain',
    this.dietPreference = 'veg',
    this.isSubmitting = false,
    this.errorMessage,
  });

  bool get step1Valid => firstName.trim().length >= 2;

  _FormState copyWith({
    String? firstName,
    String? emoji,
    MemberRelation? relation,
    AgeGroup? ageGroup,
    int? ageYears,
    double? weightKg,
    double? heightCm,
    String? goal,
    String? dietPreference,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) => _FormState(
    firstName:      firstName      ?? this.firstName,
    emoji:          emoji          ?? this.emoji,
    relation:       relation       ?? this.relation,
    ageGroup:       ageGroup       ?? this.ageGroup,
    ageYears:       ageYears       ?? this.ageYears,
    weightKg:       weightKg       ?? this.weightKg,
    heightCm:       heightCm       ?? this.heightCm,
    goal:           goal           ?? this.goal,
    dietPreference: dietPreference ?? this.dietPreference,
    isSubmitting:   isSubmitting   ?? this.isSubmitting,
    errorMessage:   clearError ? null : errorMessage ?? this.errorMessage,
  );
}

// ── Screen ─────────────────────────────────────────────────────────────────────

class AddFamilyMemberScreen extends ConsumerStatefulWidget {
  /// Pass an existing [FamilyMember] to edit; `null` means add new.
  final FamilyMember? editMember;

  const AddFamilyMemberScreen({super.key, this.editMember});

  @override
  ConsumerState<AddFamilyMemberScreen> createState() =>
      _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends ConsumerState<AddFamilyMemberScreen> {
  static const int _totalSteps = 4;

  late final PageController _pageController;
  late _FormState _form;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Pre-fill if editing
    final m = widget.editMember;
    _form = m == null
        ? const _FormState()
        : _FormState(
            firstName:      m.firstName,
            emoji:          m.emoji,
            relation:       m.relation,
            ageGroup:       m.ageGroup,
            ageYears:       m.ageYears,
            weightKg:       m.weightKg ?? 60.0,
            heightCm:       m.heightCm ?? 165.0,
            goal:           m.goal ?? 'maintain',
            dietPreference: m.dietPreference ?? 'veg',
          );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  bool get _isCurrentStepValid => switch (_currentStep) {
    0 => _form.step1Valid,
    _ => true,
  };

  void _goToStep(int step) {
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onNext() async {
    HapticFeedback.lightImpact();
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      _goToStep(_currentStep);
    } else {
      await _submit();
    }
  }

  void _onBack() {
    HapticFeedback.lightImpact();
    if (_currentStep == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _currentStep--);
      _goToStep(_currentStep);
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    setState(() => _form = _form.copyWith(isSubmitting: true, clearError: true));

    try {
      final actions = ref.read(familyActionsProvider);
      final authUser = ref.read(authProvider).value;
      if (authUser == null) throw Exception('Not authenticated');

      // Build the calorie-estimated member
      final draft = FamilyMember(
        id:             widget.editMember?.id,
        ownerId:        authUser.id,
        firstName:      _form.firstName.trim(),
        emoji:          _form.emoji,
        relation:       _form.relation,
        ageGroup:       _form.ageGroup,
        ageYears:       _form.ageYears,
        weightKg:       _form.weightKg,
        heightCm:       _form.heightCm,
        goal:           _form.goal,
        dietPreference: _form.dietPreference,
        isActive:       false,
        createdAt:      widget.editMember?.createdAt,
      );

      if (widget.editMember != null) {
        await actions.updateMember(draft);
      } else {
        await actions.addMember(draft);
      }

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _form = _form.copyWith(
        isSubmitting: false,
        errorMessage: e.toString(),
      ));
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editMember != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    color: AppColors.neutral700,
                    onPressed: _onBack,
                  ),
                  Expanded(
                    child: _StepIndicator(
                      totalSteps: _totalSteps,
                      currentStep: _currentStep,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Title
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  isEditing ? 'Edit Member' : 'Add Family Member',
                  style: AppTypography.headingMd.copyWith(color: AppColors.neutral500),
                ),
              ),
            ),
            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _Step1Identity(
                    form: _form,
                    onUpdate: (updated) => setState(() => _form = updated),
                  ),
                  _Step2Body(
                    form: _form,
                    onUpdate: (updated) => setState(() => _form = updated),
                  ),
                  _Step3Goals(
                    form: _form,
                    onUpdate: (updated) => setState(() => _form = updated),
                  ),
                  _Step4Summary(form: _form),
                ],
              ),
            ),
            // Error
            if (_form.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Text(
                  _form.errorMessage!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.error500),
                  textAlign: TextAlign.center,
                ),
              ),
            // CTA button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ThaliButton(
                label: _currentStep == _totalSteps - 1
                    ? (isEditing ? 'Save Changes' : 'Add to Family')
                    : 'Continue',
                onTap: _isCurrentStepValid ? _onNext : null,
                isLoading: _form.isSubmitting,
                leadingIcon: _currentStep == _totalSteps - 1
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step Indicator ─────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;
  const _StepIndicator({required this.totalSteps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final isActive = i <= currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: isActive ? AppColors.saffron500 : AppColors.neutral100,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

// ── Step 1: Who are they? ──────────────────────────────────────────────────────

const List<String> _avatarEmojis = [
  '👦', '👧', '👨', '👩', '👴', '👵', '🧑', '👶',
  '🧒', '👱', '🧔', '👩‍🦰', '👩‍🦱', '👨‍🦳', '👩‍🦳', '🧓',
  '🧕', '👲', '🙎', '🤵',
];

class _Step1Identity extends StatefulWidget {
  final _FormState form;
  final ValueChanged<_FormState> onUpdate;
  const _Step1Identity({required this.form, required this.onUpdate});

  @override
  State<_Step1Identity> createState() => _Step1IdentityState();
}

class _Step1IdentityState extends State<_Step1Identity> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.form.firstName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Who are they?', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'Tell us a bit about this family member',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 36),

          // Name
          _FieldLabel('First name'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (v) => widget.onUpdate(form.copyWith(firstName: v)),
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral900),
            decoration: _inputDecoration('e.g. Priya, Dadu, Chotu'),
          ),

          const SizedBox(height: 28),

          // Relation
          _FieldLabel('Relation to you'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MemberRelation.values.map((r) {
              return _SelectChip(
                label: r.label,
                emoji: r.emoji,
                isSelected: form.relation == r,
                onTap: () => widget.onUpdate(form.copyWith(relation: r)),
              );
            }).toList(),
          ),

          const SizedBox(height: 28),

          // Avatar emoji picker
          _FieldLabel('Choose an avatar'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.neutral50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neutral100),
            ),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: _avatarEmojis.map((e) {
                final isSelected = form.emoji == e;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onUpdate(form.copyWith(emoji: e));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.saffron500.withValues(alpha: 0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.saffron500
                            : Colors.transparent,
                        width: isSelected ? 2 : 0,
                      ),
                    ),
                    child: Center(
                      child: Text(e, style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step 2: Age & Body ─────────────────────────────────────────────────────────

class _Step2Body extends StatelessWidget {
  final _FormState form;
  final ValueChanged<_FormState> onUpdate;
  const _Step2Body({required this.form, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Age & Body', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'Used to calculate daily calorie needs',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 32),

          // Age group tabs
          _FieldLabel('Age group'),
          const SizedBox(height: 12),
          _AgeGroupSelector(
            selected: form.ageGroup,
            onChanged: (g) => onUpdate(form.copyWith(ageGroup: g)),
          ),

          const SizedBox(height: 24),

          // Exact age (optional)
          _FieldLabel('Exact age (optional)'),
          const SizedBox(height: 8),
          _AgeField(
            value: form.ageYears,
            ageGroup: form.ageGroup,
            onChanged: (v) => onUpdate(form.copyWith(ageYears: v)),
          ),

          const SizedBox(height: 28),

          // Weight
          _FieldLabel('Weight'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: form.weightKg,
            min: 10,
            max: 120,
            step: 0.5,
            unit: 'kg',
            onChanged: (v) => onUpdate(form.copyWith(weightKg: v)),
          ),

          const SizedBox(height: 28),

          // Height
          _FieldLabel('Height'),
          const SizedBox(height: 8),
          _ValueSlider(
            value: form.heightCm,
            min: 60,
            max: 220,
            step: 1,
            unit: 'cm',
            onChanged: (v) => onUpdate(form.copyWith(heightCm: v)),
          ),
        ],
      ),
    );
  }
}

class _AgeGroupSelector extends StatelessWidget {
  final AgeGroup selected;
  final ValueChanged<AgeGroup> onChanged;

  const _AgeGroupSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: AgeGroup.values.map((g) {
          final isActive = selected == g;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(g);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isActive
                      ? const [
                          BoxShadow(
                            color: Color(0x15000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  g.shortLabel,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSm.copyWith(
                    color: isActive ? AppColors.saffron600 : AppColors.neutral500,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AgeField extends StatefulWidget {
  final int? value;
  final AgeGroup ageGroup;
  final ValueChanged<int?> onChanged;

  const _AgeField({
    required this.value,
    required this.ageGroup,
    required this.onChanged,
  });

  @override
  State<_AgeField> createState() => _AgeFieldState();
}

class _AgeFieldState extends State<_AgeField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.value != null ? widget.value.toString() : '',
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String get _rangeHint => switch (widget.ageGroup) {
    AgeGroup.child  => '0–12 years',
    AgeGroup.teen   => '13–17 years',
    AgeGroup.adult  => '18–59 years',
    AgeGroup.senior => '60+ years',
  };

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (v) {
        final parsed = int.tryParse(v);
        widget.onChanged(parsed);
      },
      style: AppTypography.bodyMd.copyWith(color: AppColors.neutral900),
      decoration: _inputDecoration(_rangeHint),
    );
  }
}

// ── Step 3: Goals & Diet ───────────────────────────────────────────────────────

const _goals = [
  ('lose_weight',  'Lose Weight',   '⚖️',  'Calorie deficit, fat loss'),
  ('maintain',     'Stay Healthy',  '💚',  'Balanced nutrition'),
  ('gain_muscle',  'Build Muscle',  '💪',  'Protein-rich, calorie surplus'),
  ('grow_tall',    'Grow Tall',     '📏',  'For children & teens'),
];

const _diets = [
  ('veg',        'Vegetarian',   '🌿'),
  ('non_veg',    'Non-Veg',      '🍗'),
  ('vegan',      'Vegan',        '🌱'),
  ('eggetarian', 'Eggetarian',   '🥚'),
];

class _Step3Goals extends StatelessWidget {
  final _FormState form;
  final ValueChanged<_FormState> onUpdate;
  const _Step3Goals({required this.form, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    // Compute a preview of estimated calories
    final preview = FamilyMember(
      ownerId: '',
      firstName: form.firstName.isNotEmpty ? form.firstName : 'Member',
      emoji: form.emoji,
      relation: form.relation,
      ageGroup: form.ageGroup,
      ageYears: form.ageYears,
      weightKg: form.weightKg,
      heightCm: form.heightCm,
      goal: form.goal,
      dietPreference: form.dietPreference,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Goals & Diet', style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            "We'll tailor the meal plan accordingly",
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 32),

          _FieldLabel('Goal'),
          const SizedBox(height: 12),
          ...(_goals.map((g) {
            final isSelected = form.goal == g.$1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onUpdate(form.copyWith(goal: g.$1));
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.saffron500.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.saffron500
                          : AppColors.neutral100,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(g.$3, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.$2,
                              style: AppTypography.labelMd
                                  .copyWith(color: AppColors.neutral900),
                            ),
                            Text(
                              g.$4,
                              style: AppTypography.bodySm
                                  .copyWith(color: AppColors.neutral500),
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.saffron500
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.saffron500
                                : AppColors.neutral200,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 14,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          })),

          const SizedBox(height: 8),
          _FieldLabel('Diet preference'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _diets.map((d) {
              return _SelectChip(
                label: d.$2,
                emoji: d.$3,
                isSelected: form.dietPreference == d.$1,
                onTap: () => onUpdate(form.copyWith(dietPreference: d.$1)),
              );
            }).toList(),
          ),

          const SizedBox(height: 28),

          // Estimated calorie preview
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.saffronGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated daily target',
                        style: AppTypography.bodySm
                            .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${preview.estimatedCalories} kcal / day',
                        style: AppTypography.headingMd
                            .copyWith(color: Colors.white),
                      ),
                      Text(
                        '~${preview.estimatedProtein}g protein',
                        style: AppTypography.bodySm
                            .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step 4: Summary ────────────────────────────────────────────────────────────

class _Step4Summary extends StatelessWidget {
  final _FormState form;
  const _Step4Summary({required this.form});

  @override
  Widget build(BuildContext context) {
    final preview = FamilyMember(
      ownerId: '',
      firstName: form.firstName.trim(),
      emoji: form.emoji,
      relation: form.relation,
      ageGroup: form.ageGroup,
      ageYears: form.ageYears,
      weightKg: form.weightKg,
      heightCm: form.heightCm,
      goal: form.goal,
      dietPreference: form.dietPreference,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Looking good!", style: AppTypography.displayLg),
          const SizedBox(height: 8),
          Text(
            'Review ${form.firstName.trim().isNotEmpty ? form.firstName.trim() : 'the profile'} before saving',
            style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
          ),
          const SizedBox(height: 36),

          // Big member preview card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.neutral100),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(form.emoji, style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 8),
                Text(
                  form.firstName.trim().isEmpty ? 'Family Member' : form.firstName.trim(),
                  style: AppTypography.headingXL,
                ),
                const SizedBox(height: 4),
                Text(
                  '${form.relation.label} · ${form.ageGroup.shortLabel}',
                  style: AppTypography.bodyMd.copyWith(color: AppColors.neutral500),
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, color: AppColors.neutral100),
                const SizedBox(height: 20),
                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _SummaryStatItem(
                      label: 'Weight',
                      value: '${form.weightKg.toStringAsFixed(1)} kg',
                      emoji: '⚖️',
                    ),
                    _SummaryStatItem(
                      label: 'Height',
                      value: '${form.heightCm.toInt()} cm',
                      emoji: '📏',
                    ),
                    if (form.ageYears != null)
                      _SummaryStatItem(
                        label: 'Age',
                        value: '${form.ageYears} yrs',
                        emoji: '🎂',
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Divider(height: 1, color: AppColors.neutral100),
                const SizedBox(height: 20),
                // Goal + diet row
                Row(
                  children: [
                    Expanded(
                      child: _SummaryTagItem(
                        label: preview.goalLabel,
                        color: AppColors.saffron500,
                        bg: AppColors.saffron100,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryTagItem(
                        label: preview.dietLabel,
                        color: AppColors.leaf600,
                        bg: AppColors.leaf100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Calorie target highlight
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.saffronGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${preview.estimatedCalories}',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'kcal / day target',
                        style: AppTypography.bodyMd.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      Text(
                        '~${preview.estimatedProtein}g protein',
                        style: AppTypography.bodySm.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatItem extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;

  const _SummaryStatItem({
    required this.label,
    required this.value,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.labelMd.copyWith(color: AppColors.neutral900)),
        Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.neutral500)),
      ],
    );
  }
}

class _SummaryTagItem extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _SummaryTagItem({
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ── Shared sub-widgets ─────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: AppTypography.labelMd.copyWith(color: AppColors.neutral700),
      );
}

InputDecoration _inputDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.neutral300),
  filled: true,
  fillColor: AppColors.neutral50,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.neutral100),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.neutral100),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.saffron500, width: 2),
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
);

class _ValueSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final double step;
  final String unit;
  final ValueChanged<double> onChanged;

  const _ValueSlider({
    required this.value,
    required this.min,
    required this.max,
    this.step = 1.0,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final display = value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Value bubble
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.saffron50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.saffron100),
          ),
          child: Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: display,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: AppColors.saffron500,
                      height: 1,
                    ),
                  ),
                  TextSpan(
                    text: '  $unit',
                    style: AppTypography.bodyLg.copyWith(
                      color: AppColors.neutral500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            activeTrackColor: AppColors.saffron500,
            inactiveTrackColor: AppColors.neutral100,
            thumbColor: Colors.white,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 13,
              elevation: 4,
              pressedElevation: 8,
            ),
            overlayColor: AppColors.saffron500.withValues(alpha: 0.12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            valueIndicatorColor: AppColors.saffron500,
            valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
            showValueIndicator: ShowValueIndicator.onlyForDiscrete,
            valueIndicatorTextStyle: AppTypography.labelMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            label: '$display $unit',
            onChanged: (v) {
              HapticFeedback.selectionClick();
              final stepped = (v / step).roundToDouble() * step;
              onChanged(stepped.clamp(min, max));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                step < 1.0 ? '${min.toStringAsFixed(1)} $unit' : '${min.toInt()} $unit',
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
              ),
              Text(
                step < 1.0 ? '${max.toStringAsFixed(1)} $unit' : '${max.toInt()} $unit',
                style: AppTypography.bodySm.copyWith(color: AppColors.neutral400),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectChip({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.saffron500.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.saffron500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          emoji.isEmpty ? label : '$emoji $label',
          style: AppTypography.labelMd.copyWith(
            color: isSelected ? AppColors.saffron600 : AppColors.neutral700,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
