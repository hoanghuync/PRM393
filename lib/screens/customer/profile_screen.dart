import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../models/rustic_models.dart';
import '../../providers/app_state.dart';

class ProfileScreenRustic extends StatelessWidget {
  const ProfileScreenRustic({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    return RusticScaffold(
      currentIndex: state.isAdmin ? 4 : 5,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    RusticImage(
                      user?.avatarUrl ?? '',
                      width: 120,
                      height: 120,
                      borderRadius: 60,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 8,
                      child: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: IconButton(
                          onPressed: () => _showProfileEditor(context),
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  user?.fullName ?? 'Guest',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(user?.phone ?? ''),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Chip(label: Text(user?.membershipLevel ?? 'Member')),
                    const SizedBox(width: 8),
                    Chip(
                      backgroundColor: AppColors.softPink,
                      label: Text('${user?.points ?? 0} Points'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _showProfileEditor(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                ),
              ),
              if (!state.isAdmin) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/wishlist'),
                    icon: const Icon(Icons.favorite_border_rounded),
                    label: const Text('Wishlist'),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.read<AppState>().logout(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
          ),
          if (!state.isAdmin) ...[
            const SizedBox(height: 26),
            Text(
              'Reservation History',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (state.myBookings.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No reservation history yet'),
              )
            else
              ...state.myBookings.map(
                (booking) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _statusColor(booking.status),
                          child: Icon(
                            _statusIcon(booking.status),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          '${DateFormat('MMM d, yyyy').format(booking.bookingDate)} - ${booking.bookingTime}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${booking.numberOfGuests} guests • ${state.tableNameById(booking.tableId)}${booking.note.isEmpty ? '' : '\n${booking.note}'}',
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(
                              booking.status,
                            ).withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _statusLabel(booking.status),
                            style: TextStyle(
                              color: _statusColor(booking.status),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        isThreeLine: booking.note.isNotEmpty,
                      ),
                      if (state.canReviewRestaurant() &&
                          (booking.status == 'confirmed' ||
                              booking.status == 'completed'))
                        Padding(
                          padding: const EdgeInsets.only(right: 12, bottom: 4),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  _showRestaurantReviewForm(context),
                              icon: const Icon(
                                Icons.rate_review_outlined,
                                size: 17,
                              ),
                              label: const Text('Rate visit'),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 22),
            Text(
              'Order History',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (state.myOrders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No order history yet'),
              )
            else
              ...state.myOrders.map(
                (order) => _OrderCard(
                  order: order,
                  state: state,
                  onReview:
                      order.status == 'completed' && state.canReviewRestaurant()
                      ? () => _showRestaurantReviewForm(context)
                      : null,
                ),
              ),
          ],
          if (state.isAdmin) ...[
            const SizedBox(height: 26),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.softPink,
                  child: Icon(Icons.forum_outlined, color: AppColors.primary),
                ),
                title: const Text(
                  'Guest feedback',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text(
                  'Review and moderate customer feedback from one place.',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/admin/feedback'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Color _statusColor(String status) => switch (status) {
    'confirmed' => Colors.green,
    'completed' => Colors.blue,
    'declined' || 'cancelled' => Colors.red,
    _ => Colors.orange,
  };

  static IconData _statusIcon(String status) => switch (status) {
    'confirmed' => Icons.check_circle_outline,
    'completed' => Icons.done_all,
    'declined' || 'cancelled' => Icons.cancel_outlined,
    _ => Icons.schedule,
  };

  static String _statusLabel(String status) => switch (status) {
    'confirmed' => 'Confirmed',
    'completed' => 'Completed',
    'declined' => 'Declined',
    'cancelled' => 'Cancelled',
    _ => 'Pending',
  };

  void _showProfileEditor(BuildContext context) {
    final user = context.read<AppState>().currentUser;
    if (user == null) return;
    final name = TextEditingController(text: user.fullName);
    final phone = TextEditingController(text: user.phone);
    String pickedImagePath = user.avatarUrl;
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final hasHttpAvatar =
              pickedImagePath.isNotEmpty &&
              (pickedImagePath.startsWith('http://') ||
                  pickedImagePath.startsWith('https://'));

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Edit Profile',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 54,
                            backgroundColor: AppColors.softPink,
                            backgroundImage: hasHttpAvatar
                                ? NetworkImage(pickedImagePath)
                                : null,
                            child: pickedImagePath.isNotEmpty && !hasHttpAvatar
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(54),
                                    child: Image.file(
                                      File(pickedImagePath),
                                      fit: BoxFit.cover,
                                      width: 108,
                                      height: 108,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.person,
                                        color: AppColors.primary,
                                        size: 54,
                                      ),
                                    ),
                                  )
                                : (pickedImagePath.isEmpty
                                      ? const Icon(
                                          Icons.person,
                                          color: AppColors.primary,
                                          size: 54,
                                        )
                                      : null),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.primary,
                              child: IconButton(
                                iconSize: 16,
                                icon: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                ),
                                onPressed: () async {
                                  final picked = await ImagePicker().pickImage(
                                    source: ImageSource.gallery,
                                  );
                                  if (picked != null) {
                                    setModalState(() {
                                      pickedImagePath = picked.path;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter your full name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Please enter a valid phone number'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        try {
                          await context.read<AppState>().updateProfile(
                            fullName: name.text.trim(),
                            phone: phone.text.trim(),
                            avatarUrl: pickedImagePath.trim(),
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Profile updated')),
                          );
                        } catch (_) {
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.read<AppState>().error ??
                                    'Unable to update your profile.',
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showRestaurantReviewForm(BuildContext context) {
    final commentController = TextEditingController();
    int selectedRating = 5;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Review Rustic Kitchen',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'How was the atmosphere, service, and overall experience?',
                    style: TextStyle(fontSize: 14, color: AppColors.textBrown),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        iconSize: 40,
                        icon: Icon(
                          starValue <= selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () =>
                            setModalState(() => selectedRating = starValue),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: commentController,
                    decoration: const InputDecoration(
                      hintText:
                          'Share your thoughts on the atmosphere, service, and food...',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your review'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      context.read<AppState>().submitReview(
                        type: 'restaurant',
                        targetId: null,
                        rating: selectedRating,
                        comment: commentController.text.trim(),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.green.shade700,
                          content: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.white),
                              SizedBox(width: 10),
                              Text('Thank you for reviewing the restaurant!'),
                            ],
                          ),
                        ),
                      );
                    },
                    child: const Text('Submit Review'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.state, this.onReview});
  final OrderModel2 order;
  final AppState state;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                order.status == 'completed'
                    ? Icons.check_circle
                    : Icons.schedule,
                color: order.status == 'completed'
                    ? Colors.green
                    : Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Order #${order.id.replaceAll('order-', '').replaceAll('promo-order-', 'P')}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                MoneyFormatter.vnd(order.totalAmount),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  RusticImage(
                    item.imageUrl,
                    width: 48,
                    height: 48,
                    borderRadius: 8,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${item.quantity}x • ${MoneyFormatter.vnd(item.price)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      final menu = state.menuItems
                          .where((m) => m.id == item.itemId)
                          .firstOrNull;
                      if (menu == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('This item is no longer on the menu'),
                          ),
                        );
                        return;
                      }
                      context.read<AppState>().addToCart(menu);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${menu.name} added to your cart'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text(
                      'Reorder',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (order.discount > 0)
            Text(
              'Discount: -${MoneyFormatter.vnd(order.discount)}',
              style: TextStyle(color: Colors.green.shade700, fontSize: 12),
            ),
          if (onReview != null) ...[
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.rate_review_outlined, size: 18),
                label: const Text('Rate this visit'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
