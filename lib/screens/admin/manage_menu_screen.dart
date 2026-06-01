import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../models/rustic_models.dart';
import '../../providers/app_state.dart';

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});
  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _search.trim().toLowerCase();
    final items = state.menuItems.where((item) {
      if (!item.isActive) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();
    return RusticScaffold(
      isAdmin: true,
      currentIndex: 1,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(36, 36, 36, 110),
        children: [
          Text(
            'Menu Management',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          const Text(
            'Manage menu items, update prices, and control their availability.',
            style: TextStyle(fontSize: 20, height: 1.45),
          ),
          const SizedBox(height: 34),
          FilledButton.icon(
            onPressed: () => _showEditor(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Menu Item'),
          ),
          const SizedBox(height: 34),
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search menu items...',
            ),
          ),
          const SizedBox(height: 28),
          if (items.isEmpty)
            const EmptyState(message: 'No menu items found')
          else
            ...items.map(
              (item) => _AdminMenuCard(
                item: item,
                onEdit: () => _showEditor(context, item: item),
              ),
            ),
        ],
      ),
    );
  }

  void _showEditor(BuildContext context, {MenuItemModel2? item}) {
    final state = context.read<AppState>();
    final name = TextEditingController(text: item?.name ?? '');
    final price = TextEditingController(
      text: item != null ? '${item.price.round()}' : '',
    );
    final description = TextEditingController(text: item?.description ?? '');
    String? selectedCategoryId = item?.categoryId ?? 'main';
    String? pickedImagePath;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
                    item == null ? 'Add Menu Item' : 'Edit Menu Item',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Item Name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter an item name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 2,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter a description'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price (VND)'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Please enter a price';
                      }
                      final parsed = double.tryParse(v);
                      if (parsed == null || parsed <= 0) {
                        return 'Price must be greater than zero';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategoryId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: state.categories
                        .where((c) => c.id != 'all')
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setModalState(() => selectedCategoryId = v),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                      );
                      if (picked != null) {
                        setModalState(() => pickedImagePath = picked.path);
                      }
                    },
                    icon: const Icon(Icons.image_outlined),
                    label: Text(
                      pickedImagePath != null
                          ? 'Image Selected'
                          : 'Choose Image',
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final now = DateTime.now();
                      final edited = MenuItemModel2(
                        id: item?.id ?? 'item-${now.millisecondsSinceEpoch}',
                        name: name.text.trim(),
                        description: description.text.trim(),
                        price: double.tryParse(price.text) ?? 0,
                        categoryId: selectedCategoryId ?? 'main',
                        imageUrl:
                            item?.imageUrl ??
                            'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=900&q=80',
                        rating: item?.rating ?? 4.8,
                        totalReviews: item?.totalReviews ?? 0,
                        isAvailable: item?.isAvailable ?? true,
                        isActive: item?.isActive ?? true,
                        isRecommended: item?.isRecommended ?? false,
                        isSignature: item?.isSignature ?? false,
                        tags: item?.tags ?? const [],
                        createdAt: item?.createdAt ?? now,
                        updatedAt: now,
                      );
                      try {
                        await state.upsertMenuItem(
                          edited,
                          localImagePath: pickedImagePath,
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              item == null
                                  ? 'Added "${edited.name}"'
                                  : 'Updated "${edited.name}"',
                            ),
                          ),
                        );
                      } catch (_) {
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.error ?? 'Unable to save this menu item.',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Save Item'),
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

class _AdminMenuCard extends StatelessWidget {
  const _AdminMenuCard({required this.item, required this.onEdit});
  final MenuItemModel2 item;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 28),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            RusticImage(
              item.imageUrl,
              height: 290,
              width: double.infinity,
              borderRadius: 0,
            ),
            Positioned(
              left: 24,
              top: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: item.isAvailable
                      ? Colors.green.shade700.withValues(alpha: .85)
                      : AppColors.primary.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.isAvailable ? 'AVAILABLE' : 'OUT OF STOCK',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      }
                      if (value == 'delete') {
                        showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Delete Item?'),
                            content: Text(
                              'Are you sure you want to delete "${item.name}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  context.read<AppState>().softDeleteMenuItem(
                                    item.id,
                                  );
                                  Navigator.pop(context);
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit Item')),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Item'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(item.description, style: const TextStyle(fontSize: 18)),
              const Divider(height: 34),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      MoneyFormatter.vnd(item.price),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text('In Stock', style: TextStyle(fontSize: 18)),
                  Switch(
                    value: item.isAvailable,
                    onChanged: (_) => context
                        .read<AppState>()
                        .toggleMenuAvailability(item.id),
                    activeThumbColor: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
