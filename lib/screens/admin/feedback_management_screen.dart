import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../models/rustic_models.dart';
import '../../providers/app_state.dart';

class FeedbackManagementScreen extends StatefulWidget {
  const FeedbackManagementScreen({super.key});

  @override
  State<FeedbackManagementScreen> createState() =>
      _FeedbackManagementScreenState();
}

class _FeedbackManagementScreenState extends State<FeedbackManagementScreen> {
  String _filter = 'All';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final reviews = context.watch<AppState>().reviews;
    final visible = reviews.where((review) {
      final matchesType =
          _filter == 'All' || review.type == _filter.toLowerCase();
      final matchesStatus =
          _statusFilter == 'All' ||
          review.status == _statusFilter.toLowerCase();
      return matchesType && matchesStatus;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final average = reviews.isEmpty
        ? 0.0
        : reviews.fold<int>(0, (sum, review) => sum + review.rating) /
              reviews.length;

    return RusticScaffold(
      title: 'Feedback management',
      isAdmin: true,
      currentIndex: 3,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 100),
        children: [
          const Text(
            'VOICE OF THE GUEST',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Feedback management',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Review guest feedback, identify service patterns, and remove inappropriate submissions.',
            style: TextStyle(color: AppColors.textBrown, height: 1.4),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Metric(
                label: 'Total feedback',
                value: '${reviews.length}',
                icon: Icons.forum_outlined,
              ),
              _Metric(
                label: 'Average rating',
                value: average.toStringAsFixed(1),
                icon: Icons.star_rounded,
              ),
              _Metric(
                label: 'Restaurant',
                value: '${reviews.where((r) => r.type == 'restaurant').length}',
                icon: Icons.storefront_outlined,
              ),
            ],
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 8,
            children: ['All', 'Restaurant', 'Food']
                .map(
                  (label) => ChoiceChip(
                    label: Text(label),
                    selected: _filter == label,
                    onSelected: (_) => setState(() => _filter = label),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: ['All', 'New', 'Reviewed', 'Hidden']
                .map(
                  (label) => ChoiceChip(
                    label: Text(label),
                    selected: _statusFilter == label,
                    onSelected: (_) => setState(() => _statusFilter = label),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'No feedback in this view yet.',
                  style: TextStyle(color: AppColors.textBrown),
                ),
              ),
            )
          else
            ...visible.map((review) => _FeedbackCard(review: review)),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 180,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.softPink,
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(
              label,
              style: const TextStyle(color: AppColors.textBrown, fontSize: 12),
            ),
          ],
        ),
      ],
    ),
  );
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.review});
  final ReviewModel review;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.softPink,
                child: Text(
                  review.userName.isEmpty
                      ? '?'
                      : review.userName[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      DateFormat(
                        'MMM d, yyyy · HH:mm',
                      ).format(review.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textBrown,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'remove') {
                    _confirmRemove(context);
                  } else {
                    context.read<AppState>().updateReviewStatus(
                      review.id,
                      value,
                    );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'reviewed',
                    child: Text('Mark reviewed'),
                  ),
                  PopupMenuItem(value: 'hidden', child: Text('Hide feedback')),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove feedback'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(
                label: Text(
                  review.type == 'restaurant'
                      ? 'Restaurant experience'
                      : 'Menu item',
                ),
              ),
              Chip(
                avatar: Icon(
                  review.status == 'reviewed'
                      ? Icons.done_rounded
                      : review.status == 'hidden'
                      ? Icons.visibility_off_outlined
                      : Icons.fiber_new_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: Text(
                  review.status[0].toUpperCase() + review.status.substring(1),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (i) => Icon(
                    Icons.star_rounded,
                    size: 17,
                    color: i < review.rating
                        ? Colors.amber.shade700
                        : AppColors.border,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(review.comment, style: const TextStyle(height: 1.45)),
        ],
      ),
    ),
  );

  Future<void> _confirmRemove(BuildContext context) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove feedback?'),
        content: const Text(
          'This will permanently remove this feedback from the customer-facing record.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (remove == true && context.mounted) {
      context.read<AppState>().deleteReview(review.id);
    }
  }
}
