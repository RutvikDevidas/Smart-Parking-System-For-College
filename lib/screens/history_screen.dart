import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../services/firestore_service.dart';
import '../utils/app_date_utils.dart';
import '../widgets/empty_state_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.rollNo,
    required this.onBackToHome,
  });

  final String rollNo;
  final VoidCallback onBackToHome;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _statusFilter = 'all';
  bool _ascending = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBackToHome,
          tooltip: 'Back to home',
        ),
      ),
      body: StreamBuilder<List<Booking>>(
        stream: FirestoreService.instance.streamUserBookings(widget.rollNo),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildStateCard(
              title: 'Unable to load history',
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
            );
          }

          final allBookings = snapshot.data ?? [];
          final filteredBookings = allBookings.where((booking) {
            if (_statusFilter == 'all') {
              return true;
            }
            return booking.status == _statusFilter;
          }).toList()
            ..sort(
              (a, b) => _ascending
                  ? a.date.compareTo(b.date)
                  : b.date.compareTo(a.date),
            );

          Booking? currentBooking;
          for (final booking in allBookings) {
            final bookingDate = DateTime.parse(booking.date);
            if (booking.status == 'active' &&
                !bookingDate.isBefore(
                  DateTime.now().subtract(const Duration(days: 1)),
                )) {
              currentBooking = booking;
              break;
            }
          }

          if (filteredBookings.isEmpty) {
            return _buildStateCard(
              title: allBookings.isEmpty
                  ? 'No bookings found'
                  : 'No matching bookings',
              message: allBookings.isEmpty
                  ? 'Try booking a slot from the home tab to see it here.'
                  : 'Change the status filter to view your other bookings.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (currentBooking != null) ...[
                Card(
                  color: const Color(0xFFE8F8EF),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFF0B6E4F),
                              foregroundColor: Colors.white,
                              child: Icon(Icons.directions_car_filled_rounded),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Current active booking',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Slot ${currentBooking.slotId} on ${AppDateUtils.prettyDate(currentBooking.date)}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _metaPill(
                              icon: Icons.commute_rounded,
                              text: currentBooking.vehicleType,
                            ),
                            _metaPill(
                              icon: Icons.pin_outlined,
                              text: currentBooking.vehicleNumber,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      DropdownButton<String>(
                        value: _statusFilter,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Status')),
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('Active'),
                          ),
                          DropdownMenuItem(
                            value: 'cancelled',
                            child: Text('Cancelled'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _statusFilter = value);
                          }
                        },
                      ),
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _ascending = !_ascending),
                        icon: Icon(
                          _ascending
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                        ),
                        label: Text(
                          _ascending ? 'Date Ascending' : 'Date Descending',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...filteredBookings.map(
                (booking) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: booking.status == 'active'
                              ? const Color(0xFFE7F6EE)
                              : const Color(0xFFFFECEC),
                          foregroundColor: booking.status == 'active'
                              ? const Color(0xFF0B6E4F)
                              : const Color(0xFFD64242),
                          child: Icon(
                            booking.status == 'active'
                                ? Icons.event_available_rounded
                                : Icons.cancel_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Slot ${booking.slotId}',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: booking.status == 'active'
                                          ? const Color(0xFFE7F6EE)
                                          : const Color(0xFFFFECEC),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      booking.status.toUpperCase(),
                                      style: TextStyle(
                                        color: booking.status == 'active'
                                            ? const Color(0xFF0B6E4F)
                                            : const Color(0xFFD64242),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(AppDateUtils.prettyDate(booking.date)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _metaPill(
                                    icon: Icons.commute_rounded,
                                    text: booking.vehicleType,
                                  ),
                                  _metaPill(
                                    icon: Icons.pin_outlined,
                                    text: booking.vehicleNumber,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (booking.status == 'active') ...[
                          const SizedBox(width: 8),
                          Column(
                            children: [
                              TextButton(
                                onPressed: () => _cancelBooking(booking.bookingId),
                                child: const Text('Cancel'),
                              ),
                              IconButton(
                                tooltip: 'Delete record',
                                onPressed: () => _deleteBooking(booking.bookingId),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ),
                        ] else ...[
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Delete record',
                            onPressed: () => _deleteBooking(booking.bookingId),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStateCard({
    required String title,
    required String message,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EmptyStateCard(
            assetPath: 'assets/images/empty_state.svg',
            title: title,
            message: message,
          ),
        ),
      ),
    );
  }

  Future<void> _cancelBooking(String bookingId) async {
    try {
      await FirestoreService.instance.cancelBooking(bookingId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking cancelled successfully.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _deleteBooking(String bookingId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete booking record?'),
          content: const Text(
            'This will permanently remove this history record from Firestore.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await FirestoreService.instance.deleteBooking(bookingId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking record deleted successfully.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Widget _metaPill({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0B6E4F)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
