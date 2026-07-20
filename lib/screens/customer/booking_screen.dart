import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/rustic_widgets.dart';
import '../../providers/app_state.dart';

class BookingScreenRustic extends StatefulWidget {
  const BookingScreenRustic({super.key});
  @override
  State<BookingScreenRustic> createState() => _BookingScreenRusticState();
}

class _BookingScreenRusticState extends State<BookingScreenRustic> {
  DateTime selectedDate = DateTime.now();
  String selectedService = 'Dinner';
  String selectedTime = '18:00';
  int guests = 2;
  String? tableId;
  final note = TextEditingController();
  bool includeCart = false;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dates = List.generate(
      4,
      (i) => DateTime.now().add(Duration(days: i)),
    );
    const serviceSlots = {
      'Breakfast': ['07:00', '07:30', '08:00', '08:30', '09:00', '09:30'],
      'Lunch': ['11:00', '11:30', '12:00', '12:30', '13:00'],
      'Dinner': ['18:00', '18:30', '19:00', '19:30', '20:00'],
    };
    final tables = state.availableTablesFor(guests);
    tableId ??= tables.isNotEmpty ? tables.first.id : null;
    final isDesktop = RusticBreakpoints.isDesktop(context);
    return RusticScaffold(
      currentIndex: 2,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          isDesktop ? 44 : 18,
          30,
          isDesktop ? 44 : 18,
          110,
        ),
        children: [
          Text(
            'YOUR TABLE AWAITS',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.7,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Reserve a Table',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontSize: isDesktop ? 48 : 38),
          ),
          const SizedBox(height: 10),
          const Text(
            'Experience sophisticated warmth. Let us prepare your place.',
            style: TextStyle(fontSize: 17, height: 1.5),
          ),
          const SizedBox(height: 22),
          const _BookingProgress(),
          const SizedBox(height: 34),
          Card(
            child: Padding(
              padding: EdgeInsets.all(isDesktop ? 28 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.textBrown,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'When are you joining us?',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    'SELECT DATE',
                    style: TextStyle(
                      letterSpacing: 1.8,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 110,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: dates
                          .map(
                            (date) => _DateBox(
                              date: date,
                              selected: _sameDay(date, selectedDate),
                              onTap: () => setState(() => selectedDate = date),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'DINING SERVICE',
                    style: TextStyle(
                      letterSpacing: 1.8,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: serviceSlots.keys
                        .map(
                          (service) => ChoiceChip(
                            label: Text(service),
                            selected: selectedService == service,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: selectedService == service
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                            onSelected: (_) => setState(() {
                              selectedService = service;
                              selectedTime = serviceSlots[service]!.first;
                              tableId = null;
                            }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'TIME SLOT',
                    style: TextStyle(
                      letterSpacing: 1.8,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: serviceSlots[selectedService]!
                        .map(
                          (time) => ChoiceChip(
                            label: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 10,
                              ),
                              child: Text(time),
                            ),
                            selected: selectedTime == time,
                            selectedColor: AppColors.softPink,
                            onSelected: (_) => setState(() {
                              selectedTime = time;
                              tableId = null;
                            }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'NUMBER OF GUESTS',
                    style: TextStyle(
                      letterSpacing: 1.8,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    children: [1, 2, 3, 4, 5, 6]
                        .map(
                          (n) => ChoiceChip(
                            label: Text(n == 6 ? '6+' : '$n'),
                            selected: guests == n,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: guests == n
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                            onSelected: (_) => setState(() {
                              guests = n;
                              tableId = null;
                            }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    initialValue: tableId,
                    decoration: const InputDecoration(
                      labelText: 'Suggested table (subject to confirmation)',
                    ),
                    items: tables
                        .map(
                          (table) => DropdownMenuItem(
                            value: table.id,
                            child: Text(
                              '${table.tableName} - ${table.capacity} guests',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => tableId = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: note,
                    decoration: const InputDecoration(labelText: 'Notes'),
                    maxLines: 2,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: includeCart,
                    onChanged: state.cart.isEmpty
                        ? null
                        : (v) => setState(() => includeCart = v),
                    title: const Text('Include cart items in the pre-order'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Stack(
            children: [
              RusticImage(
                'https://images.unsplash.com/photo-1558030006-450675393462?auto=format&fit=crop&w=1000&q=80',
                height: 210,
                width: double.infinity,
                borderRadius: 14,
              ),
              Positioned(
                left: 28,
                bottom: 28,
                child: Text(
                  'Pre-order Menu',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineLarge?.copyWith(color: Colors.white),
                ),
              ),
              Positioned(
                right: 28,
                bottom: 26,
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    onPressed: () => context.push('/menu'),
                    icon: const Icon(Icons.arrow_forward, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: tableId == null ? null : () => _confirmBooking(context),
            child: const Text('Confirm Reservation'),
          ),
        ],
      ),
    );
  }

  void _confirmBooking(BuildContext context) {
    final state = context.read<AppState>();
    final dateStr = DateFormat('MMM d, yyyy').format(selectedDate);
    final tableName = state.tableNameById(tableId!);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Reservation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ConfirmRow(
              icon: Icons.calendar_today,
              text: '$dateStr - $selectedTime',
            ),
            const SizedBox(height: 8),
            _ConfirmRow(icon: Icons.people, text: '$guests guests'),
            const SizedBox(height: 8),
            _ConfirmRow(icon: Icons.table_restaurant, text: tableName),
            if (note.text.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              _ConfirmRow(icon: Icons.note, text: note.text.trim()),
            ],
            if (includeCart && state.cart.isNotEmpty) ...[
              const SizedBox(height: 8),
              _ConfirmRow(
                icon: Icons.shopping_cart,
                text: 'Pre-order: ${MoneyFormatter.vnd(state.cartSubtotal)}',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              state.createBooking(
                date: selectedDate,
                time: selectedTime,
                guests: guests,
                tableId: tableId!,
                note: note.text,
                includeCart: includeCart,
              );
              Navigator.pop(context);
              setState(() {
                selectedDate = DateTime.now();
                selectedService = 'Dinner';
                selectedTime = '18:00';
                guests = 2;
                tableId = null;
                note.clear();
                includeCart = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.green.shade700,
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'Reservation submitted! The restaurant will confirm it shortly.',
                      ),
                    ],
                  ),
                ),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.textBrown),
      const SizedBox(width: 10),
      Expanded(child: Text(text)),
    ],
  );
}

class _BookingProgress extends StatelessWidget {
  const _BookingProgress();
  @override
  Widget build(BuildContext context) => Row(
    children: const [
      _BookingStep(number: '1', label: 'Details', active: true),
      Expanded(child: Divider(indent: 10, endIndent: 10)),
      _BookingStep(number: '2', label: 'Table', active: false),
      Expanded(child: Divider(indent: 10, endIndent: 10)),
      _BookingStep(number: '3', label: 'Confirm', active: false),
    ],
  );
}

class _BookingStep extends StatelessWidget {
  const _BookingStep({
    required this.number,
    required this.label,
    required this.active,
  });
  final String number;
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      CircleAvatar(
        radius: 15,
        backgroundColor: active ? AppColors.primary : AppColors.muted,
        child: Text(
          number,
          style: TextStyle(
            color: active ? Colors.white : AppColors.textBrown,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: 5),
      Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    ],
  );
}

class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.date,
    required this.selected,
    required this.onTap,
  });
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: 112,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: selected ? AppColors.darkSurface : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.darkSurface : AppColors.border,
        ),
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: Color(0x241C110E),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            (date.year == DateTime.now().year &&
                    date.month == DateTime.now().month &&
                    date.day == DateTime.now().day)
                ? 'TODAY'
                : [
                    'MON',
                    'TUE',
                    'WED',
                    'THU',
                    'FRI',
                    'SAT',
                    'SUN',
                  ][date.weekday - 1],
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textBrown,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 34,
              color: selected ? Colors.white : AppColors.textBrown,
            ),
          ),
        ],
      ),
    ),
  );
}
