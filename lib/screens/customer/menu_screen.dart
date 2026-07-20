import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../providers/app_state.dart';

class MenuScreenRustic extends StatefulWidget {
  const MenuScreenRustic({super.key});
  @override
  State<MenuScreenRustic> createState() => _MenuScreenRusticState();
}

class _MenuScreenRusticState extends State<MenuScreenRustic> {
  String categoryId = 'all';
  String search = '';
  _MenuSort sort = _MenuSort.featured;
  int page = 0;

  void _resetPage() => page = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = [...state.itemsByCategory(categoryId, search)];
    switch (sort) {
      case _MenuSort.priceLowToHigh:
        items.sort((a, b) => a.price.compareTo(b.price));
      case _MenuSort.priceHighToLow:
        items.sort((a, b) => b.price.compareTo(a.price));
      case _MenuSort.featured:
        break;
    }
    return RusticScaffold(
      currentIndex: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= RusticBreakpoints.desktop;
          final horizontalPadding = desktop ? 44.0 : 18.0;
          final columns = constraints.maxWidth >= 1280 ? 3 : 2;
          final pageSize = desktop ? 9 : 6;
          final pageCount = (items.length / pageSize).ceil();
          final safePage = pageCount == 0
              ? 0
              : page.clamp(0, pageCount - 1).toInt();
          final start = safePage * pageSize;
          final visibleItems = items.skip(start).take(pageSize).toList();
          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              28,
              horizontalPadding,
              110,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CURATED FOR EVERY MOMENT',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Discover our menu',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Seasonal ingredients, thoughtful flavors, made for sharing.',
                        ),
                      ],
                    ),
                  ),
                  if (desktop)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softPink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${items.length} dishes',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                padding: EdgeInsets.all(desktop ? 18 : 12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 28,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (value) => setState(() {
                    search = value;
                    _resetPage();
                  }),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search dishes, ingredients...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: state.categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    final selected = categoryId == category.id;
                    return ChoiceChip(
                      label: Text(category.name),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.darkSurface,
                      backgroundColor: AppColors.card,
                      side: BorderSide(
                        color: selected
                            ? AppColors.darkSurface
                            : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textBrown,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() {
                        categoryId = category.id;
                        _resetPage();
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<_MenuSort>(
                  initialValue: sort,
                  onSelected: (value) => setState(() {
                    sort = value;
                    _resetPage();
                  }),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _MenuSort.featured,
                      child: Text('Featured'),
                    ),
                    PopupMenuItem(
                      value: _MenuSort.priceLowToHigh,
                      child: Text('Price: low to high'),
                    ),
                    PopupMenuItem(
                      value: _MenuSort.priceHighToLow,
                      child: Text('Price: high to low'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sort_rounded, size: 19),
                        const SizedBox(width: 8),
                        Text(
                          _sortLabel(sort),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.expand_more_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                child: items.isEmpty
                    ? const EmptyState(
                        key: ValueKey('empty-menu'),
                        message: 'No matching menu items found',
                      )
                    : desktop
                    ? GridView.builder(
                        key: ValueKey('$categoryId-$search-${items.length}'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleItems.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 18,
                          mainAxisSpacing: 18,
                          mainAxisExtent: 395,
                        ),
                        itemBuilder: (context, index) => MenuFoodCard(
                          item: visibleItems[index],
                          inGrid: true,
                        ),
                      )
                    : Column(
                        key: ValueKey('$categoryId-$search-${items.length}'),
                        children: [
                          for (final item in visibleItems)
                            MenuFoodCard(item: item),
                        ],
                      ),
              ),
              if (pageCount > 1) ...[
                const SizedBox(height: 24),
                _Pagination(
                  currentPage: safePage,
                  pageCount: pageCount,
                  onPageChanged: (nextPage) => setState(() => page = nextPage),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

enum _MenuSort { featured, priceLowToHigh, priceHighToLow }

String _sortLabel(_MenuSort sort) => switch (sort) {
  _MenuSort.featured => 'Sort: featured',
  _MenuSort.priceLowToHigh => 'Price: low to high',
  _MenuSort.priceHighToLow => 'Price: high to low',
};

class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.currentPage,
    required this.pageCount,
    required this.onPageChanged,
  });
  final int currentPage;
  final int pageCount;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final visiblePages = <int>{0, currentPage, pageCount - 1}.toList()..sort();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.outlined(
          onPressed: currentPage == 0
              ? null
              : () => onPageChanged(currentPage - 1),
          icon: const Icon(Icons.chevron_left_rounded),
          tooltip: 'Previous page',
        ),
        const SizedBox(width: 6),
        for (var position = 0; position < visiblePages.length; position++) ...[
          if (position > 0 &&
              visiblePages[position] - visiblePages[position - 1] > 1)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Text('…', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          _PageButton(
            page: visiblePages[position],
            selected: visiblePages[position] == currentPage,
            onPressed: () => onPageChanged(visiblePages[position]),
          ),
          if (position < visiblePages.length - 1) const SizedBox(width: 5),
        ],
        const SizedBox(width: 6),
        IconButton.outlined(
          onPressed: currentPage >= pageCount - 1
              ? null
              : () => onPageChanged(currentPage + 1),
          icon: const Icon(Icons.chevron_right_rounded),
          tooltip: 'Next page',
        ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({
    required this.page,
    required this.selected,
    required this.onPressed,
  });
  final int page;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 40,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: selected ? AppColors.primary : AppColors.card,
        foregroundColor: selected ? Colors.white : AppColors.textDark,
        side: const BorderSide(color: AppColors.border),
      ),
      child: Text('${page + 1}'),
    ),
  );
}
