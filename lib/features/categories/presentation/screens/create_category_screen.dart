import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/categories/presentation/widgets/category_name_field.dart';
import 'package:lumina/features/categories/presentation/widgets/color_grid.dart';
import 'package:lumina/features/categories/presentation/widgets/icon_grid.dart';
import 'package:lumina/l10n/app_localizations.dart';

class CreateCategoryScreen extends StatefulWidget {
  const CreateCategoryScreen({
    super.key,
    this.initialType = CategoryEntity.typeExpense,
  });

  final String initialType;

  @override
  State<CreateCategoryScreen> createState() => _CreateCategoryScreenState();
}

class _CreateCategoryScreenState extends State<CreateCategoryScreen> {
  final _nameController = TextEditingController();
  late String _selectedType;
  var _selectedColor = 0xFF00B4D8;
  var _selectedIcon = 'health';
  String? _errorMessage;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _nameController.addListener(() {
      if (_errorMessage != null) setState(() => _errorMessage = null);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    final loc = AppLocalizations.of(context)!;
    final rawName = _nameController.text.trim();

    if (rawName.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _errorMessage = loc.accountNameRequired);
      return;
    }

    final catState = context.read<CategoriesCubit>().state;
    if (catState is CategoriesLoaded) {
      final nameLower = rawName.toLowerCase();
      final exists = catState.items.any(
        (c) =>
            c.name.trim().toLowerCase() == nameLower ||
            c.localizedName(loc).toLowerCase() == nameLower,
      );
      if (exists) {
        HapticFeedback.heavyImpact();
        setState(() => _errorMessage = loc.categoryAlreadyExists);
        return;
      }
    }

    setState(() => _saving = true);
    HapticFeedback.lightImpact();

    final saved = await context.read<CategoriesCubit>().addCategory(
          name: rawName,
          iconKey: _selectedIcon,
          colorHex: _selectedColor,
          type: _selectedType,
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (saved) {
      Navigator.pop(context);
    } else {
      // Duplicates are caught above; anything left is a save error.
      HapticFeedback.heavyImpact();
      setState(() => _errorMessage = loc.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          loc.newCategory,
          style: TextStyle(
            color: mainText,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: mainText,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _handleSave,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    loc.create,
                    style: const TextStyle(
                      color: LuminaColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
          const SizedBox(width: LuminaDimensions.paddingS),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(LuminaDimensions.paddingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? LuminaColors.error.withValues(alpha: 0.14)
                        : LuminaColors.errorSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: LuminaColors.error),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: LuminaColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: isDark
                                ? LuminaColors.error
                                : LuminaColors.errorDeep,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                loc.categoryType.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: secondaryText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _TypeCard(
                      label: loc.expense,
                      selected: _selectedType == CategoryEntity.typeExpense,
                      isDark: isDark,
                      secondaryText: secondaryText,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _selectedType = CategoryEntity.typeExpense,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeCard(
                      label: loc.incomeType,
                      selected: _selectedType == CategoryEntity.typeIncome,
                      isDark: isDark,
                      secondaryText: secondaryText,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _selectedType = CategoryEntity.typeIncome,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CategoryNameField(controller: _nameController),
              const SizedBox(height: 28),
              ColorGrid(
                selectedColor: _selectedColor,
                onChanged: (c) => setState(() => _selectedColor = c),
              ),
              const SizedBox(height: 28),
              IconGrid(
                selectedIcon: _selectedIcon,
                activeColor: _selectedColor,
                onChanged: (i) => setState(() => _selectedIcon = i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.secondaryText,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unselectedBg =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? LuminaColors.primary : unselectedBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? LuminaColors.primary : borderColor,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: LuminaColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : secondaryText,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
