import 'package:flutter/material.dart';
import 'primary_button.dart';

class SensorSummaryBar extends StatelessWidget {
  final int jumlahSensor;
  final bool simulasiAktif;
  final VoidCallback onToggleSimulasi;
  final VoidCallback onSimpanSemua;

  const SensorSummaryBar({
    super.key,
    required this.jumlahSensor,
    required this.simulasiAktif,
    required this.onToggleSimulasi,
    required this.onSimpanSemua,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '$jumlahSensor pos aktif',
              style: theme.textTheme.titleMedium,
            ),
          ),
          Row(
            children: [
              PrimaryButton(
                label: simulasiAktif ? 'Stop Auto' : 'Auto Sim',
                icon: simulasiAktif
                    ? Icons.pause_circle_outline
                    : Icons.play_circle_outline,
                onPressed: onToggleSimulasi,
              ),
              const SizedBox(width: 8),
              PrimaryButton(
                label: 'Catat',
                icon: Icons.save_outlined,
                onPressed: onSimpanSemua,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
