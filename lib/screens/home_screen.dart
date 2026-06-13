import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/booking.dart';
import '../services/firestore_service.dart';
import '../utils/app_date_utils.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/slot_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.rollNo});

  final String rollNo;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _slots = [
    'A1',
    'A2',
    'A3',
    'A4',
    'B1',
    'B2',
    'B3',
    'B4',
    'C1',
    'C2',
    'C3',
    'C4',
  ];

  DateTime _selectedDate = DateTime.now();
  final _vehicleNumberController = TextEditingController();
  String _vehicleType = 'Scooty';
  String? _selectedSlot;
  bool _isBooking = false;

  @override
  void dispose() {
    _vehicleNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateKey = AppDateUtils.toFirestoreDate(_selectedDate);
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 640;
    final slotColumns = screenWidth >= 900
        ? 4
        : screenWidth >= 560
        ? 3
        : 2;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<Booking>>(
        stream: FirestoreService.instance.streamBookingsForDate(dateKey),
        builder: (context, snapshot) {
          final bookedSlots =
              snapshot.data?.map((booking) => booking.slotId).toSet() ?? {};

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isCompact) ...[
                        Center(
                          child: SvgPicture.asset(
                            'assets/images/parking_hero.svg',
                            height: 92,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF2FF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Smart College Parking',
                                    style: TextStyle(
                                      color: Color(0xFF2F80ED),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'Find a slot before you reach campus',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Choose your date, vehicle details, and an available slot. Each student can reserve one active slot per day.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF52605A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isCompact) ...[
                            const SizedBox(width: 12),
                            SvgPicture.asset(
                              'assets/images/parking_hero.svg',
                              height: 110,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.calendar_today_rounded),
                            label: Text(AppDateUtils.prettyDate(dateKey)),
                            onPressed: _pickDate,
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.local_parking_rounded),
                            label: Text(_selectedSlot ?? 'No slot selected'),
                            onPressed: null,
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.two_wheeler_rounded),
                            label: Text(_vehicleType),
                            onPressed: null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _summaryTile(
                            context,
                            icon: Icons.event_available_rounded,
                            label: 'Available',
                            value: '${_slots.length - bookedSlots.length}',
                            color: const Color(0xFF0F8A5F),
                          ),
                          _summaryTile(
                            context,
                            icon: Icons.block_rounded,
                            label: 'Booked',
                            value: '${bookedSlots.length}',
                            color: const Color(0xFFE5484D),
                          ),
                          _summaryTile(
                            context,
                            icon: Icons.grid_view_rounded,
                            label: 'Total',
                            value: '${_slots.length}',
                            color: const Color(0xFF2F80ED),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parking Slots',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Red slots are already booked for ${AppDateUtils.prettyDate(dateKey)}.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            if (isCompact) ...[
                              TextFormField(
                                controller: _vehicleNumberController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: 'Vehicle Number',
                                  hintText: 'MH12AB1234',
                                  prefixIcon: Icon(Icons.pin_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: _vehicleType,
                                decoration: const InputDecoration(
                                  labelText: 'Vehicle Type',
                                  prefixIcon: Icon(Icons.commute_rounded),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Scooty',
                                    child: Text('Scooty'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Bike',
                                    child: Text('Bike'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Car',
                                    child: Text('Car'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _vehicleType = value);
                                  }
                                },
                              ),
                            ] else
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _vehicleNumberController,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      decoration: const InputDecoration(
                                        labelText: 'Vehicle Number',
                                        hintText: 'MH12AB1234',
                                        prefixIcon: Icon(Icons.pin_outlined),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _vehicleType,
                                      decoration: const InputDecoration(
                                        labelText: 'Vehicle Type',
                                        prefixIcon: Icon(Icons.commute_rounded),
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'Scooty',
                                          child: Text('Scooty'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Bike',
                                          child: Text('Bike'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Car',
                                          child: Text('Car'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _vehicleType = value);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          _LegendDot(color: Color(0xFF0F8A5F), label: 'Open'),
                          SizedBox(width: 14),
                          _LegendDot(color: Color(0xFFE5484D), label: 'Booked'),
                          SizedBox(width: 14),
                          _LegendDot(color: Color(0xFF2F80ED), label: 'Selected'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _slots.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: slotColumns,
                              childAspectRatio: isCompact ? 0.95 : 1,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemBuilder: (context, index) {
                          final slotId = _slots[index];
                          return SlotCard(
                            slotId: slotId,
                            isBooked: bookedSlots.contains(slotId),
                            isSelected: _selectedSlot == slotId,
                            onTap: () => setState(() => _selectedSlot = slotId),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isBooking ? null : () => _book(dateKey),
                          icon: _isBooking
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.book_online_rounded),
                          label: Text(
                            _isBooking ? 'Booking...' : 'Book Parking',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<Booking?>(
                stream: FirestoreService.instance.streamCurrentActiveBooking(
                  widget.rollNo,
                ),
                builder: (context, activeSnapshot) {
                  final booking = activeSnapshot.data;
                  if (booking == null) {
                    return const EmptyStateCard(
                      assetPath: 'assets/images/empty_state.svg',
                      title: 'No active booking',
                      message:
                          'Your next booking will appear here once you reserve a slot.',
                    );
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFE4F4ED),
                                foregroundColor: Color(0xFF0F8A5F),
                                child: Icon(Icons.confirmation_num_outlined),
                              ),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: isCompact ? screenWidth - 112 : 320,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Current Active Booking',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      'Reserved for ${AppDateUtils.prettyDate(booking.date)}',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE7F6EE),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(
                                    color: Color(0xFF0F8A5F),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _detailChip(
                                context,
                                icon: Icons.local_parking_rounded,
                                label: 'Slot ${booking.slotId}',
                              ),
                              _detailChip(
                                context,
                                icon: Icons.two_wheeler_rounded,
                                label: booking.vehicleType,
                              ),
                              _detailChip(
                                context,
                                icon: Icons.pin_outlined,
                                label: booking.vehicleNumber,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _selectedSlot = null;
      });
    }
  }

  Future<void> _book(String dateKey) async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a parking slot.')),
      );
      return;
    }
    if (_vehicleNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your vehicle number.')),
      );
      return;
    }

    setState(() => _isBooking = true);
    try {
      await FirestoreService.instance.createBooking(
        rollNo: widget.rollNo,
        slotId: _selectedSlot!,
        date: dateKey,
        vehicleNumber: _vehicleNumberController.text.trim().toUpperCase(),
        vehicleType: _vehicleType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Slot $_selectedSlot booked for $dateKey.')),
      );
      setState(() {
        _selectedSlot = null;
        _vehicleNumberController.clear();
        _vehicleType = 'Scooty';
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isBooking = false);
      }
    }
  }

  Widget _summaryTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailChip(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0F8A5F)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
