import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../providers/app_state.dart';

class AdminDashboardScreenRustic extends StatelessWidget {
  const AdminDashboardScreenRustic({super.key});

  Future<void> _seedFirebase(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Seed Firebase data?'),
        content: const Text(
          'This adds or updates the sample restaurant data using stable document IDs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Seed Data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AppState>().seedDemoData();
      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Firebase sample data is ready.')),
      );
    } catch (exception) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Unable to seed Firebase: $exception')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final todayStr = DateFormat('MMM dd, yyyy').format(DateTime.now());
    return RusticScaffold(
      isAdmin: true,
      currentIndex: 0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= RusticBreakpoints.desktop;
          final padding = desktop ? 40.0 : 20.0;
          final contentWidth = constraints.maxWidth - (padding * 2);
          final cardWidth = desktop ? (contentWidth - 32) / 3 : contentWidth;
          return ListView(
            padding: EdgeInsets.fromLTRB(padding, 28, padding, 110),
            children: [
              Text(
                'OPERATIONS AT A GLANCE',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Good morning, team',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                "Here's what is happening across the restaurant today.",
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(todayStr),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(190, 50),
                    ),
                    onPressed: () => _seedFirebase(context),
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Seed Firebase Data'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _RevenueCard(value: state.todayRevenue),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _AdminMetric(
                      title: 'New Bookings',
                      value: '${state.todayBookings}',
                      subtitle: "For tonight's service",
                      icon: Icons.book_online_outlined,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _AdminMetric(
                      title: 'Pending Requests',
                      value: '${state.pendingBookings.length}',
                      subtitle: 'Awaiting confirmation',
                      icon: Icons.pending_actions_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _OccupancyCard(
                rate: state.occupancyRate,
                occupied: state.activeTables
                    .where((table) => table.status == 'occupied')
                    .length,
                total: state.activeTables.length,
              ),
              const SizedBox(height: 16),
              _ServicePulse(
                bookings: state.todayBookings,
                pending: state.pendingBookings.length,
                occupied: state.activeTables
                    .where((table) => table.status == 'occupied')
                    .length,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServicePulse extends StatelessWidget {
  const _ServicePulse({
    required this.bookings,
    required this.pending,
    required this.occupied,
  });
  final int bookings;
  final int pending;
  final int occupied;

  @override
  Widget build(BuildContext context) {
    final values = [
      bookings,
      pending,
      occupied,
      bookings + pending,
      occupied + 1,
    ];
    final maxValue = values.reduce((a, b) => a > b ? a : b).clamp(1, 999);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Service pulse',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 4),
          const Text(
            'A quick view of today’s operational activity.',
            style: TextStyle(color: AppColors.textBrown, fontSize: 13),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 96,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                values.length,
                (index) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: values[index] / maxValue),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Container(
                        height: 18 + (72 * value),
                        decoration: BoxDecoration(
                          color: index == values.length - 1
                              ? AppColors.accent
                              : AppColors.softPink,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  const _RevenueCard({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 245,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F6D57), Color(0xFF1D4638)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x30397A60),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.payments_outlined, color: Colors.white),
              Spacer(),
              _TrendBadge(),
            ],
          ),
          const Spacer(),
          const Text(
            "Today's revenue",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MoneyFormatter.vnd(value),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontSize: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(999),
    ),
    child: const Text(
      '+12%',
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
    ),
  );
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.softPink,
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 34),
          Text(title, style: const TextStyle(fontSize: 24)),
          Text(value, style: Theme.of(context).textTheme.displayLarge),
          Text(subtitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class _OccupancyCard extends StatelessWidget {
  const _OccupancyCard({
    required this.rate,
    required this.occupied,
    required this.total,
  });
  final double rate;
  final int occupied;
  final int total;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Table Occupancy', style: TextStyle(fontSize: 24)),
                Text(
                  '${(rate * 100).round()}%',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                Text(
                  '$occupied/$total Tables seated',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              value: rate,
              strokeWidth: 14,
              color: AppColors.textBrown,
              backgroundColor: AppColors.muted,
            ),
          ),
        ],
      ),
    ),
  );
}
