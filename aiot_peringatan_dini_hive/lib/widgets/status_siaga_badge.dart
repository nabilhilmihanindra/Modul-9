import 'package:flutter/material.dart';
import '../models/sensor_bencana.dart';

class StatusSiagaBadge extends StatelessWidget {
  final StatusSiaga status;

  const StatusSiagaBadge({super.key, required this.status});

  Color _warnaStatus() {
    switch (status) {
      case StatusSiaga.aman:
        return Colors.green;
      case StatusSiaga.waspada:
        return Colors.orange;
      case StatusSiaga.siaga:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = _warnaStatus();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: warna,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
