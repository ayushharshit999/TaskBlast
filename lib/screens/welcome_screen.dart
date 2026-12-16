import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/add_task_sheet.dart';

const _heroAvatars = ['😄', '🦊', '🚀', '🦄', '🐱', '⚡', '🐼', '🌟'];

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.store});

  final TaskStore store;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();

  String _selectedAvatar = _heroAvatars.first;
  late final Set<String> _selectedCategoryIds = widget.store
      .defaultCategories()
      .map((c) => c.id)
      .toSet();
  bool _showNameError = false;

  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _goToSetup() {
    setState(() => _page = 1);
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _goToWelcome() {
    FocusScope.of(context).unfocus();
    setState(() => _page = 0);
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleCategory(String id) {
    setState(() {
      if (_selectedCategoryIds.contains(id)) {
        if (_selectedCategoryIds.length > 1) {
          _selectedCategoryIds.remove(id);
        }
      } else {
        _selectedCategoryIds.add(id);
      }
    });
  }

  void _finishOnboarding() {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    final chosenCategories = widget.store
        .defaultCategories()
        .where((c) => _selectedCategoryIds.contains(c.id))
        .toList();

    widget.store.completeOnboarding(
      name: trimmed,
      avatar: _selectedAvatar,
      selectedCategories: chosenCategories,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page == 1) _goToWelcome();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceTint,
        body: SafeArea(
          child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _WelcomeIntroStep(onNext: _goToSetup),
            _SetupProfileStep(
              nameController: _nameController,
              showNameError: _showNameError,
              selectedAvatar: _selectedAvatar,
              categories: widget.store.defaultCategories(),
              selectedCategoryIds: _selectedCategoryIds,
              onBack: _goToWelcome,
              onNameChanged: () {
                if (_showNameError && _nameController.text.trim().isNotEmpty) {
                  setState(() => _showNameError = false);
                } else {
                  setState(() {});
                }
              },
              onSelectAvatar: (emoji) =>
                  setState(() => _selectedAvatar = emoji),
              onToggleCategory: _toggleCategory,
              onFinish: _finishOnboarding,
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// ── Step 1: Figma WelcomeScreen (57:190) ───────────────────────────────────

class _WelcomeIntroStep extends StatelessWidget {
  const _WelcomeIntroStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    const features = [
      (
        emoji: '✅',
        title: 'Create quests fast',
        subtitle: 'Add tasks with categories, due dates and priority.',
        color: Color(0xFFFFF2C2),
      ),
      (
        emoji: '⏰',
        title: 'Never miss a deadline',
        subtitle: 'Set reminders for the things that matter.',
        color: Color(0xFFD1F5EA),
      ),
      (
        emoji: '🏆',
        title: 'Level up daily',
        subtitle: 'Earn badges, streaks and weekly triumphs.',
        color: Color(0xFFE1D8FF),
      ),
      (
        emoji: '🎨',
        title: 'Make it yours',
        subtitle: 'Pick fun icons and colors for categories.',
        color: Color(0xFFD0ECFF),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Hero badge
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2C2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.ink,
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text('🚀', style: TextStyle(fontSize: 44)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Welcome to',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.family,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'TaskBlast 💥',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.family,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Turn your to-dos into epic quests!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Feature cards
                  for (var i = 0; i < features.length; i++) ...[
                    _FeatureCard(
                      emoji: features[i].emoji,
                      title: features[i].title,
                      subtitle: features[i].subtitle,
                      color: features[i].color,
                    ),
                    if (i < features.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            key: const Key('welcome-lets-go'),
            label: "Let's Go! 🚀",
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      decoration: hardShadowCard(color: color, radius: 16, shadowOffset: 4),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppText.family,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: AppText.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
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

// ── Step 2: Interactive Profile & Starter Setup ────────────────────────────

class _SetupProfileStep extends StatelessWidget {
  const _SetupProfileStep({
    required this.nameController,
    required this.showNameError,
    required this.selectedAvatar,
    required this.categories,
    required this.selectedCategoryIds,
    required this.onBack,
    required this.onNameChanged,
    required this.onSelectAvatar,
    required this.onToggleCategory,
    required this.onFinish,
  });

  final TextEditingController nameController;
  final bool showNameError;
  final String selectedAvatar;
  final List<TaskCategory> categories;
  final Set<String> selectedCategoryIds;
  final VoidCallback onBack;
  final VoidCallback onNameChanged;
  final ValueChanged<String> onSelectAvatar;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final nameOk = nameController.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: Column(
        children: [
          // Top bar
          Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: hardShadowCard(radius: 12, shadowOffset: 3),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.ink,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Set Up Your Quest! 🎯', style: AppText.title),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Let's personalize your space so you start fresh.",
                    style: AppText.greeting,
                  ),
                  const SizedBox(height: 20),

                  // Name input
                  const Text("WHAT'S YOUR NAME? 🧑‍🚀", style: AppText.section),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('onboarding-name'),
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => onNameChanged(),
                    style: AppText.body,
                    decoration: InputDecoration(
                      hintText: 'e.g. Sam, Maya, Jordan...',
                      hintStyle: AppText.body.copyWith(
                        color: AppColors.disabledText,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: showNameError
                              ? AppColors.danger
                              : AppColors.ink,
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: showNameError
                              ? AppColors.danger
                              : AppColors.ink,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: showNameError
                              ? AppColors.danger
                              : AppColors.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (showNameError) ...[
                    const SizedBox(height: 6),
                    const Text(
                      '⚠️ Tell us your name before blastoff!',
                      style: TextStyle(
                        fontFamily: AppText.family,
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),

                  // Avatar picker
                  const Text('PICK YOUR HERO AVATAR ✨', style: AppText.section),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                    children: [
                      for (final emoji in _heroAvatars)
                        GestureDetector(
                          key: Key('avatar-$emoji'),
                          onTap: () => onSelectAvatar(emoji),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selectedAvatar == emoji
                                  ? AppColors.primarySubtle
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selectedAvatar == emoji
                                    ? AppColors.primary
                                    : AppColors.ink,
                                width: selectedAvatar == emoji ? 3 : 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.ink,
                                  offset: Offset(0, 3),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Starter categories
                  const Text(
                    'STARTER CATEGORIES (TAP TO TOGGLE) 🏷️',
                    style: AppText.section,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: [
                      for (final cat in categories)
                        _StarterCategoryChip(
                          category: cat,
                          selected: selectedCategoryIds.contains(cat.id),
                          onTap: () => onToggleCategory(cat.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            key: const Key('onboarding-finish'),
            label: 'Start My Adventure! 🎉',
            enabledLook: nameOk,
            onPressed: onFinish,
          ),
        ],
      ),
    );
  }
}

class _StarterCategoryChip extends StatelessWidget {
  const _StarterCategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? category.color : AppColors.surface,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected ? category.color : AppColors.ink,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.ink,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              category.chipLabel,
              style: TextStyle(
                fontFamily: AppText.family,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_rounded, size: 15, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}
