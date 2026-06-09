import 'package:flutter/material.dart';

class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE7F6EE),
          foregroundColor: const Color(0xFF0B6E4F),
          child: Icon(icon),
        ),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
