import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/rustic_models.dart';
import '../../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/money_formatter.dart';

/// Shared responsive breakpoints. Keeping these in one place prevents the
/// intermediate tablet layout from mixing desktop navigation with mobile cards.
class RusticBreakpoints {
  static const tablet = 600.0;
  static const desktop = 1024.0;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;
}

class RusticScaffold extends StatelessWidget {
  const RusticScaffold({
    super.key,
    required this.child,
    this.title = 'Rustic Kitchen',
    this.currentIndex = 0,
    this.showBottomNav = true,
    this.isAdmin = false,
  });
  final Widget child;
  final String title;
  final int currentIndex;
  final bool showBottomNav;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final resolvedIsAdmin =
        isAdmin || context.select<AppState, bool>((state) => state.isAdmin);
    final isDesktop = RusticBreakpoints.isDesktop(context);
    return Scaffold(
      appBar: isDesktop && showBottomNav
          ? null
          : AppBar(
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Builder(
                    builder: (innerContext) => IconButton(
                      onPressed: () {
                        if (resolvedIsAdmin && !isDesktop) {
                          Scaffold.of(innerContext).openDrawer();
                        } else if (isDesktop) {
                          context.go(resolvedIsAdmin ? '/admin' : '/home');
                        } else {
                          context.go('/profile');
                        }
                      },
                      icon: Icon(
                        resolvedIsAdmin && !isDesktop
                            ? Icons.menu
                            : isDesktop
                            ? Icons.restaurant_rounded
                            : Icons.person_outline,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              title: Text(title),
              actions: [
                if (!resolvedIsAdmin)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Badge(
                      isLabelVisible:
                          context.select<AppState, int>((s) => s.cartCount) > 0,
                      label: Text(
                        '${context.select<AppState, int>((s) => s.cartCount)}',
                      ),
                      backgroundColor: AppColors.primary,
                      child: IconButton(
                        onPressed: () => context.push('/cart'),
                        icon: const Icon(Icons.shopping_bag_outlined),
                      ),
                    ),
                  ),
              ],
            ),
      body: isDesktop
          ? Row(
              children: [
                if (showBottomNav) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 0, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: _RusticNavigationRail(
                        currentIndex: currentIndex,
                        isAdmin: resolvedIsAdmin,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1440),
                      child: child,
                    ),
                  ),
                ),
              ],
            )
          : child,
      drawer: resolvedIsAdmin && !isDesktop ? const RusticAdminDrawer() : null,
      bottomNavigationBar: showBottomNav && !isDesktop
          ? RusticBottomNav(
              currentIndex: currentIndex,
              isAdmin: resolvedIsAdmin,
            )
          : null,
    );
  }
}

List<(String, String, IconData, IconData)> _navigationItems(bool isAdmin) =>
    isAdmin
    ? [
        (
          '/admin',
          'Overview',
          Icons.space_dashboard_outlined,
          Icons.space_dashboard_rounded,
        ),
        (
          '/admin/menu',
          'Menu',
          Icons.restaurant_menu_outlined,
          Icons.restaurant_menu_rounded,
        ),
        (
          '/admin/reservations',
          'Bookings',
          Icons.calendar_month_outlined,
          Icons.calendar_month_rounded,
        ),
        (
          '/admin/feedback',
          'Feedback',
          Icons.forum_outlined,
          Icons.forum_rounded,
        ),
        (
          '/profile',
          'Profile',
          Icons.person_outline_rounded,
          Icons.person_rounded,
        ),
      ]
    : [
        ('/home', 'Home', Icons.home_outlined, Icons.home_rounded),
        (
          '/menu',
          'Menu',
          Icons.restaurant_menu_outlined,
          Icons.restaurant_menu_rounded,
        ),
        (
          '/booking',
          'Booking',
          Icons.calendar_month_outlined,
          Icons.calendar_month_rounded,
        ),
        (
          '/cart',
          'Cart',
          Icons.shopping_bag_outlined,
          Icons.shopping_bag_rounded,
        ),
        (
          '/wishlist',
          'Wishlist',
          Icons.favorite_border_rounded,
          Icons.favorite_rounded,
        ),
        (
          '/profile',
          'Profile',
          Icons.person_outline_rounded,
          Icons.person_rounded,
        ),
      ];

class _RusticNavigationRail extends StatelessWidget {
  const _RusticNavigationRail({
    required this.currentIndex,
    required this.isAdmin,
  });

  final int currentIndex;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final items = _navigationItems(isAdmin);
    final selected = currentIndex.clamp(0, items.length - 1);
    return SizedBox(
      width: 230,
      child: ColoredBox(
        color: const Color(0xFFFFF9F5),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SidebarBrand(),
              const SizedBox(height: 32),
              Text(
                isAdmin ? 'MANAGEMENT' : 'DISCOVER',
                style: const TextStyle(
                  color: AppColors.textBrown,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < items.length; index++)
                _SidebarDestination(
                  label: items[index].$2,
                  icon: items[index].$3,
                  selectedIcon: items[index].$4,
                  selected: selected == index,
                  onTap: () => context.go(items[index].$1),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.muted,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Thoughtful dining,\nbeautiful moments.',
                        style: TextStyle(
                          color: AppColors.textBrown,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
          ),
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(Icons.restaurant_rounded, color: Colors.white),
        ),
      ),
      SizedBox(width: 11),
      Expanded(
        child: Text(
          'Rustic\nKitchen',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.05,
          ),
        ),
      ),
    ],
  );
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? AppColors.softPink : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                selected ? selectedIcon : icon,
                color: selected ? AppColors.primary : AppColors.textBrown,
                size: 21,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textBrown,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class RusticBottomNav extends StatelessWidget {
  const RusticBottomNav({
    super.key,
    required this.currentIndex,
    this.isAdmin = false,
  });
  final int currentIndex;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    // Keep the mobile bar to five destinations; Wishlist remains available
    // from Profile while desktop exposes it in the sidebar.
    final items = _navigationItems(
      isAdmin,
    ).where((item) => isAdmin || item.$1 != '/wishlist').toList();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: currentIndex.clamp(0, items.length - 1),
          onDestinationSelected: (index) => context.go(items[index].$1),
          destinations: [
            for (final item in items)
              NavigationDestination(
                icon: Icon(item.$3),
                selectedIcon: Icon(item.$4, color: AppColors.primary),
                label: item.$2,
              ),
          ],
        ),
      ),
    );
  }
}

class RusticAdminDrawer extends StatelessWidget {
  const RusticAdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final hasHttpAvatar =
        user?.avatarUrl.isNotEmpty == true &&
        (user!.avatarUrl.startsWith('http://') ||
            user.avatarUrl.startsWith('https://'));

    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.softPink,
              backgroundImage: hasHttpAvatar
                  ? NetworkImage(user.avatarUrl)
                  : null,
              child: user?.avatarUrl.isNotEmpty == true && !hasHttpAvatar
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Image.file(
                        File(user!.avatarUrl),
                        fit: BoxFit.cover,
                        width: 80,
                        height: 80,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.person,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                    )
                  : (user?.avatarUrl.isEmpty == true || user?.avatarUrl == null
                        ? const Icon(
                            Icons.person,
                            color: AppColors.primary,
                            size: 40,
                          )
                        : null),
            ),
            accountName: Text(
              user?.fullName ?? 'Admin',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            accountEmail: Text(
              user?.email ?? 'admin@rustic.dev',
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.dashboard_outlined,
              color: AppColors.primary,
            ),
            title: const Text(
              'Overview / Dashboard',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.restaurant_menu,
              color: AppColors.primary,
            ),
            title: const Text(
              'Menu Management',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin/menu');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.calendar_month_outlined,
              color: AppColors.primary,
            ),
            title: const Text(
              'Reservation Management',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin/reservations');
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.table_restaurant_outlined,
              color: AppColors.primary,
            ),
            title: const Text(
              'Table Management',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin/tables');
            },
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined, color: AppColors.primary),
            title: const Text(
              'Feedback Management',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/admin/feedback');
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppColors.primary),
            title: const Text(
              'Profile',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              context.go('/profile');
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Log Out',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.pop(context);
              context.read<AppState>().logout();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class RusticImage extends StatelessWidget {
  const RusticImage(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });
  final String url;
  final double? height;
  final double? width;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: isNetwork
          ? CachedNetworkImage(
              imageUrl: url,
              height: height,
              width: width,
              fit: fit,
              placeholder: (context, url) => Container(
                height: height,
                width: width,
                color: AppColors.muted,
              ),
              errorWidget: (context, url, error) => Container(
                height: height,
                width: width,
                color: AppColors.muted,
                child: const Icon(Icons.restaurant),
              ),
            )
          : (url.isNotEmpty
                ? Image.file(
                    File(url),
                    height: height,
                    width: width,
                    fit: fit,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: height,
                      width: width,
                      color: AppColors.muted,
                      child: const Icon(Icons.restaurant),
                    ),
                  )
                : Container(
                    height: height,
                    width: width,
                    color: AppColors.muted,
                    child: const Icon(Icons.restaurant),
                  )),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final actionButton = action == null
        ? null
        : TextButton(
            onPressed: onAction,
            child: Text(
              action!,
              style: const TextStyle(color: AppColors.primary),
            ),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (actionButton == null) {
          return Text(title, style: Theme.of(context).textTheme.titleLarge);
        }
        if (constraints.maxWidth < 430) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Align(alignment: Alignment.centerRight, child: actionButton),
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            actionButton,
          ],
        );
      },
    );
  }
}

class MenuFoodCard extends StatelessWidget {
  const MenuFoodCard({
    super.key,
    required this.item,
    this.compact = false,
    this.inGrid = false,
  });
  final MenuItemModel2 item;
  final bool compact;
  final bool inGrid;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final favorite = state.favorites.contains(item.id);
    final canOrder = item.isActive && item.isAvailable;
    return InkWell(
      onTap: () => context.push('/menu/${item.id}'),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: compact ? 282 : double.infinity,
        margin: EdgeInsets.only(
          right: compact ? 18 : 0,
          bottom: compact || inGrid ? 0 : 24,
        ),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 26,
              offset: Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Opacity(
                  opacity: canOrder ? 1 : .55,
                  child: RusticImage(
                    item.imageUrl,
                    height: compact ? 160 : 205,
                    width: double.infinity,
                    borderRadius: 0,
                  ),
                ),
                if (!canOrder)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Out of Stock',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: .92),
                    child: IconButton(
                      onPressed: () =>
                          context.read<AppState>().toggleFavorite(item.id),
                      icon: Icon(
                        favorite ? Icons.favorite : Icons.favorite_border,
                        color: AppColors.textBrown,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontSize: compact ? 16 : 18),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softPink.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.primary,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              MoneyFormatter.rating(item.rating),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          MoneyFormatter.vnd(item.price),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: canOrder
                            ? AppColors.primary
                            : AppColors.muted,
                        child: IconButton(
                          onPressed: () {
                            final added = context.read<AppState>().addToCart(
                              item,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text(
                                  added
                                      ? '${item.name} added to your cart'
                                      : '${item.name} is currently out of stock',
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            canOrder ? Icons.add : Icons.block,
                            color: canOrder
                                ? Colors.white
                                : AppColors.textBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

class RusticSkeleton extends StatefulWidget {
  const RusticSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 14,
  });
  final double width;
  final double height;
  final double borderRadius;

  @override
  State<RusticSkeleton> createState() => _RusticSkeletonState();
}

class _RusticSkeletonState extends State<RusticSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Opacity(
      opacity: .48 + (_controller.value * .42),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      ),
    ),
  );
}
