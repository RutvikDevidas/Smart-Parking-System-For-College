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
        title: const Text('Parking History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: widget.onBackToHome,
          tooltip: 'Back to booking',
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
                  ? 'Book a slot from the booking tab to see records here.'
                  : 'Change the status filter to view other bookings.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (currentBooking != null) ...[
                _CurrentBookingCard(booking: currentBooking),
                const SizedBox(height: 12),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Records',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: DropdownButton<String>(
                              value: _statusFilter,
                              underline: const SizedBox.shrink(),
                              borderRadius: BorderRadius.circular(8),
                              items: const [
                                DropdownMenuItem(
                                  value: 'all',
                                  child: Text('All Status'),
                                ),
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
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _ascending = !_ascending),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...filteredBookings.map(
                (booking) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryBookingCard(
                    booking: booking,
                    onCancel: () => _cancelBooking(booking.bookingId),
                    onDelete: () => _deleteBooking(booking.bookingId),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStateCard({required String title, required String message}) {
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
}

class _CurrentBookingCard extends StatelessWidget {
  const _CurrentBookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: const Color(0xFFE4F4ED),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF0F8A5F),
                  foregroundColor: Colors.white,
                  child: Icon(Icons.local_parking_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current active booking',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Slot ${booking.slotId} on ${AppDateUtils.prettyDate(booking.date)}',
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
                _MetaPill(
                  icon: Icons.commute_rounded,
                  text: booking.vehicleType,
                ),
                _MetaPill(
                  icon: Icons.pin_outlined,
                  text: booking.vehicleNumber,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryBookingCard extends StatelessWidget {
  const _HistoryBookingCard({
    required this.booking,
    required this.onCancel,
    required this.onDelete,
  });

  final Booking booking;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = booking.status == 'active';
    final statusColor = active ? const Color(0xFF0F8A5F) : const Color(0xFFE5484D);
    final statusBg = active ? const Color(0xFFE4F4ED) : const Color(0xFFFFECEC);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: statusBg,
              foregroundColor: statusColor,
              child: Icon(
                active ? Icons.event_available_rounded : Icons.cancel_outlined,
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
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          booking.status.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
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
                      _MetaPill(
                        icon: Icons.commute_rounded,
                        text: booking.vehicleType,
                      ),
                      _MetaPill(
                        icon: Icons.pin_outlined,
                        text: booking.vehicleNumber,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                if (active)
                  TextButton(onPressed: onCancel, child: const Text('Cancel')),
                IconButton(
                  tooltip: 'Delete record',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0F8A5F)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
