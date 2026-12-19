import 'package:flutter/material.dart';
import '../models/sensor_bencana.dart';
import 'status_siaga_badge.dart';

class SensorCard extends StatelessWidget {
  final SensorBencana sensor;
  final AmbangBatas? batas;
  final VoidCallback onSimulasi;
  final VoidCallback onInputManual;

  const SensorCard({
    super.key,
    required this.sensor,
    this.batas,
    required this.onSimulasi,
    required this.onInputManual,
  });

  IconData _ikonSensor(JenisSensor jenis) {
    switch (jenis) {
      case JenisSensor.ketinggianAir:
        return Icons.water_drop_outlined;
      case JenisSensor.pergeseranTanah:
        return Icons.landscape_outlined;
      case JenisSensor.curahHujan:
        return Icons.thunderstorm_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = sensor.jenis.evaluasiStatus(sensor.nilaiTerkini, batas: batas);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_ikonSensor(sensor.jenis), color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sensor.jenis.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                StatusSiagaBadge(status: status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Lokasi: ${sensor.lokasiPos}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${sensor.nilaiTerkini} ${sensor.jenis.satuan}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Update: ${sensor.waktuTerakhir}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Simulasi & Simpan',
                      onPressed: onSimulasi,
                      icon: Icon(
                        Icons.sensors,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Input Manual',
                      onPressed: onInputManual,
                      icon: Icon(
                        Icons.edit_note,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
