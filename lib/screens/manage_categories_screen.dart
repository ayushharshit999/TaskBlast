import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/screens/add_category_screen.dart';
import 'package:to_do_list/theme/app_colors.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key, required this.store});

  final TaskStore store;

  Future<void> _openAdd(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddCategoryScreen(store: store),
      ),
    );
  }

  Future<void> _openEdit(BuildContext context, TaskCategory category) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddCategoryScreen(store: store, editCategory: category),
      ),
    );
  }

  void _tryDelete(BuildContext context, TaskCategory category) {
    HapticFeedback.lightImpact();
    final result = store.deleteCategory(category.id);
    if (result == -2) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Keep at least 1 category! 🏷️')),
        );
    } else if (result > 0) {
      // Category is in use — show a warning
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Can\'t delete "${category.name}" — $result task${result == 1 ? '' : 's'} still use it 🚫',
            ),
          ),
        );
    } else if (result == 0) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('"${category.name}" deleted ✨'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Row(
                    children: [
                      _BackButton(
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      const Text('Categories 🏷️', style: AppText.title),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Swipe left to delete · Tap to edit',
                    style: AppText.greeting.copyWith(fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Category list ──────────────────────────────────────
                Expanded(
                  child: store.categories.isEmpty
                      ? _EmptyState(onAdd: () => _openAdd(context))
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            24, 0, 24,
                            24 + MediaQuery.viewPaddingOf(context).bottom,
                          ),
                          itemCount: store.categories.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final category = store.categories[index];
                            final taskCount = store.tasks
                                .where((t) => t.categoryId == category.id)
                                .length;
                            return _CategoryRow(
                              category: category,
                              taskCount: taskCount,
                              isLastCategory: store.categories.length <= 1,
                              onTap: () => _openEdit(context, category),
                              onDelete: () => _tryDelete(context, category),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          // ── Add FAB ───────────────────────────────────────────────────
          floatingActionButton: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: GestureDetector(
              onTap: () => _openAdd(context),
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.ink,
                      offset: Offset(0, 4),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Add Category',
                      style: AppText.button.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Category row ───────────────────────────────────────────────────────────

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.taskCount,
    required this.isLastCategory,
    required this.onTap,
    required this.onDelete,
  });

  final TaskCategory category;
  final int taskCount;
  final bool isLastCategory;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(category.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        // Block if tasks exist or if it's the last remaining category
        if (taskCount > 0 || isLastCategory) {
          onDelete();
          return false;
        }
        return true;
      },
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.ink, width: 2),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.ink, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.ink,
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              // Color dot
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 14),
              // Name + task count
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: AppText.body),
                    const SizedBox(height: 2),
                    Text(
                      '$taskCount task${taskCount == 1 ? '' : 's'}',
                      style: AppText.greeting.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Edit hint icon
              const Icon(
                Icons.edit_rounded,
                size: 18,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏷️', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            const Text(
              'No categories yet!',
              style: AppText.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add Category" below to create your first one.',
              style: AppText.greeting,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Back button ────────────────────────────────────────────────────────────

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.ink,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: const Icon(
          Icons.chevron_left_rounded,
          color: AppColors.ink,
          size: 24,
        ),
      ),
    );
  }
}
