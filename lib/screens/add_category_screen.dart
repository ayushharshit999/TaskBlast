import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/add_task_sheet.dart';

const categoryEmojis = [
  '📚', '🎮', '🏀', '⚽', '🎨',
  '🎵', '🐶', '🍕', '🏠', '💪',
  '📝', '🎯', '🚀', '💻', '🌿',
  '🎸', '🤸', '✈️', '🧩', '🌟',
];

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({
    super.key,
    required this.store,
    this.editCategory,
  });

  final TaskStore store;
  final TaskCategory? editCategory;

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  late final _name = TextEditingController(
    text: widget.editCategory?.name ?? '',
  );
  late String _emoji = widget.editCategory?.emoji ?? '🎨';
  late Color _color = widget.editCategory?.color ?? AppColors.creativeAccent;
  bool _showError = false;

  bool get _isEditing => widget.editCategory != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _nameOk => _name.text.trim().isNotEmpty;

  void _submit() {
    if (!_nameOk) {
      setState(() => _showError = true);
      return;
    }
    if (_isEditing) {
      widget.store.updateCategory(
        id: widget.editCategory!.id,
        name: _name.text,
        emoji: _emoji,
        color: _color,
      );
    } else {
      widget.store.addCategory(
        name: _name.text,
        emoji: _emoji,
        color: _color,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _nameOk ? _name.text.trim() : 'Art Club';
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            24, 12, 24,
            24 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            // ── Header ──────────────────────────────────────────────
            Row(
              children: [
                _BackButton(onTap: () => Navigator.of(context).pop()),
                const SizedBox(width: 12),
                Text(
                  _isEditing ? 'Edit Category ✏️' : 'Create Category 🎨',
                  style: AppText.title,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Category name ────────────────────────────────────────
            const Text("WHAT'S THE NAME? 🤔", style: AppText.section),
            const SizedBox(height: 8),
            TextField(
              key: const Key('category-name'),
              controller: _name,
              onChanged: (_) => setState(() {
                if (_showError) _showError = !_nameOk;
              }),
              style: AppText.body,
              decoration: InputDecoration(
                hintText: 'e.g. Gaming, Music...',
                hintStyle: AppText.body.copyWith(color: AppColors.disabledText),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.ink, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _showError ? AppColors.danger : AppColors.ink,
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _showError ? AppColors.danger : AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
            if (_showError) ...[
              const SizedBox(height: 6),
              const Text(
                'Oops! Give your category a name 🙈',
                style: TextStyle(
                  fontFamily: AppText.family,
                  color: AppColors.danger,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 22),

            // ── Emoji picker ─────────────────────────────────────────
            const Text('CHOOSE AN ICON! 👾', style: AppText.section),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final emoji in categoryEmojis)
                  _EmojiButton(
                    emoji: emoji,
                    selected: emoji == _emoji,
                    onTap: () => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 22),

            // ── Color picker ─────────────────────────────────────────
            const Text('PICK A LUCKY COLOR! 🎨', style: AppText.section),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final color in AppColors.swatches)
                  GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.ink,
                          width: color.toARGB32() == _color.toARGB32() ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ink,
                            offset: const Offset(0, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: color.toARGB32() == _color.toARGB32()
                          ? const Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),

            // ── Preview ──────────────────────────────────────────────
            const Text('PREVIEW 👀', style: AppText.section),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: _color,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.ink, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.ink,
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Text(
                  '$preview $_emoji',
                  style: AppText.body.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── CTA ───────────────────────────────────────────────────
            PrimaryButton(
              label: _isEditing ? 'Save Changes ✅' : 'Save Category ✨',
              enabledLook: _nameOk,
              onPressed: _submit,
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

// ── Emoji button ───────────────────────────────────────────────────────────

class _EmojiButton extends StatelessWidget {
  const _EmojiButton({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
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
        child: Text(emoji, style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}
