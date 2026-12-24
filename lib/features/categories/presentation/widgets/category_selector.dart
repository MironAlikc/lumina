import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/categories/presentation/screens/create_category_screen.dart';
import 'package:lumina/l10n/app_localizations.dart';

class CategorySelector extends StatefulWidget {
  const CategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    this.autoSelect = true,
    this.recentCategoryIds = const [],
    this.middle,
  });

  /// Optional content between the type tabs and the category row (the add
  /// screen puts the amount there). When set, the selector fills the height
  /// it is given and [middle] takes the free space.
  final Widget? middle;

  final CustomCategory? selectedCategory;
  final ValueChanged<CustomCategory> onSelected;
  final bool autoSelect;

  /// Category ids ordered from most recently used. These go first, so the
  /// usual choice is one tap away (and is auto-selected for new records).
  final List<String> recentCategoryIds;

  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  late String _type;
  bool _didAutoSelect = false;

  @override
  void initState() {
    super.initState();
    _type = widget.selectedCategory?.type ?? CustomCategory.typeExpense;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _autoSelect(context.read<CategoriesCubit>().state);
    });
  }

  @override
  void didUpdateWidget(CategorySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = widget.selectedCategory;
    if (selected != null &&
        selected != oldWidget.selectedCategory &&
        selected.type != _type) {
      _type = selected.type;
    }
  }

  List<CustomCategory> _forType(CategoriesState state, String type) {
    if (state is! CategoriesLoaded) return const [];
    final list = [
      for (final c in state.categories)
        if (c.type == type) c,
    ];
    final recent = widget.recentCategoryIds;
    if (recent.isEmpty || list.length < 2) return list;

    final rank = <String, int>{
      for (var i = recent.length - 1; i >= 0; i--) recent[i]: i,
    };
    final original = <String, int>{
      for (var i = 0; i < list.length; i++) list[i].id: i,
    };
    // Used categories by recency, then the rest in their usual order.
    list.sort((a, b) {
      final ra = rank[a.id];
      final rb = rank[b.id];
      if (ra != null && rb != null) return ra.compareTo(rb);
      if (ra != null) return -1;
      if (rb != null) return 1;
      return original[a.id]!.compareTo(original[b.id]!);
    });
    return list;
  }

  void _autoSelect(CategoriesState state) {
    if (!widget.autoSelect ||
        _didAutoSelect ||
        widget.selectedCategory != null) {
      return;
    }
    final list = _forType(state, _type);
    if (list.isEmpty) return;
    _didAutoSelect = true;
    widget.onSelected(list.first);
  }

  void _selectType(String type) {
    if (_type == type) return;
    HapticFeedback.selectionClick();
    setState(() => _type = type);

    final next = _forType(context.read<CategoriesCubit>().state, type);
    if (next.isNotEmpty) widget.onSelected(next.first);
  }

  Future<void> _openCreateCategory() async {
    HapticFeedback.lightImpact();
    final cubit = context.read<CategoriesCubit>();
    final before = {
      for (final c in _forType(cubit.state, _type)) c.id,
    };

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: CreateCategoryScreen(initialType: _type),
        ),
      ),
    );

    if (!mounted) return;
    final created = _forType(cubit.state, _type)
        .where((c) => !before.contains(c.id))
        .toList();
    if (created.isNotEmpty) widget.onSelected(created.last);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    final accountCount = context.select(
      (AccountCubit c) => c.state.accounts.length,
    );
    final showTransfer =
        accountCount >= 2 || _type == CustomCategory.typeTransfer;
    final canCreate = _type != CustomCategory.typeTransfer;

    return BlocListener<CategoriesCubit, CategoriesState>(
      listener: (_, state) => _autoSelect(state),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize:
            widget.middle == null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
            child: Wrap(
              spacing: 8,
              children: [
                _TypeTab(
                  title: loc.expense,
                  selected: _type == CustomCategory.typeExpense,
                  secondaryText: secondaryText,
                  onTap: () => _selectType(CustomCategory.typeExpense),
                ),
                _TypeTab(
                  title: loc.incomeType,
                  selected: _type == CustomCategory.typeIncome,
                  secondaryText: secondaryText,
                  onTap: () => _selectType(CustomCategory.typeIncome),
                ),
                if (showTransfer)
                  _TypeTab(
                    title: loc.transfer,
                    selected: _type == CustomCategory.typeTransfer,
                    secondaryText: secondaryText,
                    onTap: () => _selectType(CustomCategory.typeTransfer),
                  ),
              ],
            ),
          ),
          if (widget.middle != null)
            Expanded(child: widget.middle!)
          else
            const SizedBox(height: 4),
          SizedBox(
            height: 82,
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              buildWhen: (_, next) => next is! CategoriesError,
              builder: (context, state) {
                if (state is CategoriesLoading) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }

                final categories = _forType(state, _type);

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 19),
                  clipBehavior: Clip.none,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length + (canCreate ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == categories.length) {
                      return _AddCategoryButton(
                        surfaceColor: surfaceColor,
                        secondaryText: secondaryText,
                        onTap: _openCreateCategory,
                      );
                    }
                    final category = categories[index];
                    return _CategoryItem(
                      category: category,
                      label: category.localizedName(loc),
                      selected: widget.selectedCategory?.id == category.id,
                      surfaceColor: surfaceColor,
                      secondaryText: secondaryText,
                      isDark: isDark,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onSelected(category);
                      },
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

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.title,
    required this.selected,
    required this.secondaryText,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? LuminaColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  title,
                  style: TextStyle(
                    color: selected ? Colors.white : secondaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.category,
    required this.label,
    required this.selected,
    required this.surfaceColor,
    required this.secondaryText,
    required this.isDark,
    required this.onTap,
  });

  final CustomCategory category;
  final String label;
  final bool selected;
  final Color surfaceColor;
  final Color secondaryText;
  final bool isDark;
  final VoidCallback onTap;

  Widget _buildLabel() {
    final oneWord = !label.trim().contains(' ');
    final text = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: oneWord ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.5,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : secondaryText,
      ),
    );
    // A long single word shrinks instead of breaking in the middle.
    return oneWord ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
  }

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 88,
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: selected ? color : surfaceColor,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: selected
                    ? color.withValues(alpha: 0.35)
                    : Colors.black.withValues(alpha: isDark ? 0.24 : 0.03),
                blurRadius: selected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      category.icon,
                      color: selected ? Colors.white : color,
                      size: 22,
                    ),
                    const SizedBox(height: 3),
                    _buildLabel(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCategoryButton extends StatelessWidget {
  const _AddCategoryButton({
    required this.surfaceColor,
    required this.secondaryText,
    required this.onTap,
  });

  final Color surfaceColor;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      label: loc.newCategory,
      child: Container(
        width: 88,
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: surfaceColor.withValues(alpha: 0.75),
          borderRadius: radius,
          border: Border.all(
            color: secondaryText.withValues(alpha: 0.25),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 22,
                  color: secondaryText,
                ),
                const SizedBox(height: 2),
                Text(
                  loc.create,
                  style: TextStyle(
                    fontSize: 10,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
