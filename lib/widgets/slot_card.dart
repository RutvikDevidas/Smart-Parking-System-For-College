import 'package:flutter/material.dart';

class SlotCard extends StatelessWidget {
  const SlotCard({
    super.key,
    required this.slotId,
    required this.isBooked,
    required this.isSelected,
    required this.onTap,
  });

  final String slotId;
  final bool isBooked;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isBooked
        ? const Color(0xFFD64242)
        : isSelected
        ? const Color(0xFF0B6E4F)
        : const Color(0xFFB8C6BE);

    return InkWell(
      onTap: isBooked ? null : onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isBooked ? color.withValues(alpha: 0.14) : Colors.white,
          border: Border.all(color: color, width: isSelected ? 2 : 1),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_parking_rounded, size: 34, color: color),
            const SizedBox(height: 8),
            Text(
              slotId,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isBooked
                  ? 'Booked'
                  : isSelected
                  ? 'Selected'
                  : 'Available',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
