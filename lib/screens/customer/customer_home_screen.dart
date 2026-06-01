import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../models/rustic_models.dart';
import '../../providers/app_state.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final signature = state.signature;
    final smartItems = state.smartRecommendations;
    return RusticScaffold(
      currentIndex: 0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= RusticBreakpoints.desktop;
          final horizontalPadding = desktop ? 44.0 : 20.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              30,
              horizontalPadding,
              110,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WELCOME BACK',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.8,
                              ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Hello, ${user?.fullName.split(' ').last ?? 'Guest'}',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'What would make today delicious?',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  if (desktop)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(178, 52),
                      ),
                      onPressed: () => context.go('/booking'),
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('Reserve a table'),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              if (!desktop)
                _QuickActions(
                  onMenu: () => context.go('/menu'),
                  onBooking: () => context.go('/booking'),
                ),
              if (state.loading && state.menuItems.isEmpty) ...[
                const SizedBox(height: 24),
                const _HomeSkeleton(),
              ] else if (state.menuItems.isEmpty) ...[
                const SizedBox(height: 96),
                Icon(
                  state.error == null
                      ? Icons.restaurant_menu_outlined
                      : Icons.cloud_off_outlined,
                  size: 58,
                  color: AppColors.textBrown,
                ),
                const SizedBox(height: 18),
                Text(
                  state.loading
                      ? 'Loading the menu...'
                      : state.error ?? 'No menu items are available right now.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 18),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: state.loading ? null : state.retryPublicData,
                    icon: state.loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ),
              ] else ...[
                if (!desktop) const SizedBox(height: 24),
                if (state.myBookings.any(
                  (booking) => booking.status == 'confirmed',
                ))
                  _UpcomingVisitCard(
                    booking: state.myBookings.firstWhere(
                      (booking) => booking.status == 'confirmed',
                    ),
                  ),
                if (state.cartCount > 0) ...[
                  const SizedBox(height: 16),
                  _ContinueOrderCard(
                    itemCount: state.cartCount,
                    total: state.cartTotal,
                  ),
                ],
                if (signature != null)
                  _SignatureCard(item: signature, desktop: desktop),
                const SizedBox(height: 40),
                SectionHeader(
                  title: state.currentMealLabel,
                  action: 'Explore menu',
                  onAction: () => context.go('/menu'),
                ),
                const SizedBox(height: 18),
                _RecommendationSection(items: smartItems, desktop: desktop),
                const SizedBox(height: 40),
                const SectionHeader(title: "Today's Promotions"),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: state.promotions
                      .where(state.isPromotionActive)
                      .map(
                        (promo) => SizedBox(
                          width: desktop
                              ? (constraints.maxWidth -
                                        (horizontalPadding * 2) -
                                        16) /
                                    2
                              : double.infinity,
                          child: _PromotionTile(
                            title: promo.title,
                            description: promo.description,
                            icon: promo.iconType == 'cake'
                                ? Icons.cake_outlined
                                : Icons.local_bar_outlined,
                            highlighted: promo.iconType != 'cake',
                            onTap: () => _showPromotion(context, promo),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showPromotion(BuildContext context, PromotionModel promotion) {
    final state = context.read<AppState>();
    final items = state.promotionItems(promotion);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              promotion.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(promotion.description),
            const SizedBox(height: 18),
            if (items.isEmpty)
              const EmptyState(
                message: 'No menu items are available for this promotion yet',
              )
            else
              ...items.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: RusticImage(
                    item.imageUrl,
                    width: 56,
                    height: 56,
                    borderRadius: 10,
                  ),
                  title: Text(item.name),
                  subtitle: Text(MoneyFormatter.vnd(item.price)),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: items.isEmpty
                  ? null
                  : () {
                      final order = context.read<AppState>().orderPromotion(
                        promotion,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            order == null
                                ? 'Unable to place this promotional order'
                                : 'Promotional combo ordered successfully',
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.flash_on),
              label: const Text('Order Combo Now'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignatureCard extends StatelessWidget {
  const _SignatureCard({required this.item, required this.desktop});
  final MenuItemModel2 item;
  final bool desktop;
  @override
  Widget build(BuildContext context) => Container(
    height: desktop ? 440 : 360,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        RusticImage(
          item.imageUrl,
          height: desktop ? 440 : 360,
          width: double.infinity,
          borderRadius: 24,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: .75)],
            ),
          ),
        ),
        Positioned(
          left: 28,
          right: 28,
          bottom: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Text(
                  "Chef's Signature",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                item.name,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontSize: desktop ? 54 : 38,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.description,
                maxLines: 2,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: desktop ? 32 : 22,
          bottom: 26,
          child: CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.secondary,
            child: IconButton(
              onPressed: () => context.go('/menu'),
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
}

class _UpcomingVisitCard extends StatelessWidget {
  const _UpcomingVisitCard({required this.booking});
  final BookingModel2 booking;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFE9F2ED),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.success.withValues(alpha: .22)),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: AppColors.success,
          child: Icon(Icons.event_available_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your table is confirmed',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                '${booking.bookingTime} · ${booking.numberOfGuests} guests',
                style: const TextStyle(
                  color: AppColors.textBrown,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () => context.go('/profile'),
          child: const Text('View'),
        ),
      ],
    ),
  );
}

class _ContinueOrderCard extends StatelessWidget {
  const _ContinueOrderCard({required this.itemCount, required this.total});
  final int itemCount;
  final double total;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.go('/cart'),
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Icon(Icons.shopping_bag_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$itemCount item${itemCount == 1 ? '' : 's'} waiting in your cart',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            MoneyFormatter.vnd(total),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: Colors.white),
        ],
      ),
    ),
  );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const RusticSkeleton(
        width: double.infinity,
        height: 300,
        borderRadius: 24,
      ),
      const SizedBox(height: 28),
      const RusticSkeleton(width: 210, height: 24),
      const SizedBox(height: 14),
      Row(
        children: const [
          Expanded(
            child: RusticSkeleton(
              width: double.infinity,
              height: 280,
              borderRadius: 22,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: RusticSkeleton(
              width: double.infinity,
              height: 280,
              borderRadius: 22,
            ),
          ),
        ],
      ),
    ],
  );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onMenu, required this.onBooking});

  final VoidCallback onMenu;
  final VoidCallback onBooking;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.restaurant_menu_rounded,
            label: 'Explore menu',
            color: AppColors.darkSurface,
            onTap: onMenu,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.calendar_month_rounded,
            label: 'Book a table',
            color: AppColors.accent,
            onTap: onBooking,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(height: 14),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendationSection extends StatefulWidget {
  const _RecommendationSection({required this.items, required this.desktop});

  final List<MenuItemModel2> items;
  final bool desktop;

  @override
  State<_RecommendationSection> createState() => _RecommendationSectionState();
}

class _RecommendationSectionState extends State<_RecommendationSection> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(double direction) {
    if (!_controller.hasClients) return;
    final target = (_controller.offset + (direction * 620)).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 350,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: widget.items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 2),
              itemBuilder: (context, index) => SizedBox(
                height: 342,
                child: MenuFoodCard(item: widget.items[index], compact: true),
              ),
            ),
          ),
        ),
        if (widget.desktop) ...[
          Positioned(
            left: 8,
            child: _CarouselButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Previous dishes',
              onPressed: () => _move(-1),
            ),
          ),
          Positioned(
            right: 8,
            child: _CarouselButton(
              icon: Icons.arrow_forward_rounded,
              tooltip: 'Next dishes',
              onPressed: () => _move(1),
            ),
          ),
        ],
      ],
    );
  }
}

class _CarouselButton extends StatelessWidget {
  const _CarouselButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkSurface.withValues(alpha: .92),
      elevation: 12,
      shadowColor: Colors.black38,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _PromotionTile extends StatelessWidget {
  const _PromotionTile({
    required this.title,
    required this.description,
    required this.icon,
    required this.highlighted,
    required this.onTap,
  });
  final String title;
  final String description;
  final IconData icon;
  final bool highlighted;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.softPink.withValues(alpha: .6)
            : AppColors.muted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? AppColors.softPink : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(description),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textBrown),
        ],
      ),
    ),
  );
}
