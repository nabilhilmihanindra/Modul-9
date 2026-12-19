import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/sensor_cubit.dart';
import '../helpers/hive_helper.dart';
import '../helpers/pengaturan_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor_bencana.dart';
import '../widgets/sensor_card.dart';
import '../widgets/sensor_summary_bar.dart';
import '../widgets/theme_toggle_button.dart';

class HalamanDashboard extends StatefulWidget {
  const HalamanDashboard({super.key});

  @override
  State<HalamanDashboard> createState() => _HalamanDashboardState();
}

class _HalamanDashboardState extends State<HalamanDashboard> {
  Timer? _timerSimulasi;
  bool _simulasiAktif = false;
  Map<JenisSensor, AmbangBatas> _ambangBatas = {};

  @override
  void initState() {
    super.initState();
    _muatAmbangBatas();
  }

  Future<void> _muatAmbangBatas() async {
    final batas = await PengaturanHelper.instance.muatSemuaAmbangBatas();
    if (!mounted) return;
    setState(() => _ambangBatas = batas);
  }

  @override
  void dispose() {
    _timerSimulasi?.cancel();
    super.dispose();
  }

  String _waktuSekarang() {
    return DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceFirst('T', ' ');
  }

  String _buatIdUnik(JenisSensor jenis) {
    return '${DateTime.now().microsecondsSinceEpoch}_${jenis.kode}';
  }

  Future<void> _simpanKeHive(SensorBencana sensor) async {
    await HiveHelper.instance.simpanPembacaan(
      PembacaanSensor(
        id: _buatIdUnik(sensor.jenis),
        jenisSensor: sensor.jenis.kode,
        nilai: sensor.nilaiTerkini,
        lokasiPos: sensor.lokasiPos,
        waktu: sensor.waktuTerakhir,
      ),
    );
  }

  Future<void> _simulasiDanSimpanSatu(SensorBencana sensor) async {
    final terbarui =
        context.read<SensorCubit>().simulasikanSatuSensor(sensor.jenis);
    await _simpanKeHive(terbarui);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tersimpan di Hive: ${terbarui.jenis.label} (${terbarui.nilaiTerkini} ${terbarui.jenis.satuan})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _simpanSemuaSensor() async {
    final cubit = context.read<SensorCubit>();
    final waktu = _waktuSekarang();
    for (final sensor in cubit.state) {
      final diperbarui = sensor.copyWith(waktuTerakhir: waktu);
      cubit.perbaruiSensor(
        jenis: diperbarui.jenis,
        nilaiBaru: diperbarui.nilaiTerkini,
        lokasiPos: diperbarui.lokasiPos,
        waktu: waktu,
      );
      await _simpanKeHive(diperbarui);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua pembacaan sensor berhasil disimpan ke Hive.'),
      ),
    );
  }

  void _toggleSimulasiBerkala() {
    if (_simulasiAktif) {
      _timerSimulasi?.cancel();
      setState(() => _simulasiAktif = false);
      return;
    }

    setState(() => _simulasiAktif = true);
    _timerSimulasi = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted) return;
      final cubit = context.read<SensorCubit>();
      for (final jenis in JenisSensor.values) {
        final terbarui = cubit.simulasikanSatuSensor(jenis);
        await _simpanKeHive(terbarui);
      }
    });
  }

  Future<void> _tampilkanDialogInputManual(SensorBencana sensor) async {
    final nilaiController = TextEditingController(
      text: sensor.nilaiTerkini.toString(),
    );
    final posController = TextEditingController(text: sensor.lokasiPos);

    final hasil = await showDialog<({double nilai, String pos})>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Input Manual ${sensor.jenis.label}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: posController,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pos',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nilaiController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Nilai (${sensor.jenis.satuan})',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final nilai = double.tryParse(
                nilaiController.text.replaceAll(',', '.'),
              );
              final pos = posController.text.trim();
              if (nilai == null || pos.isEmpty) return;
              Navigator.pop(context, (nilai: nilai, pos: pos));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil != null && mounted) {
      final waktu = _waktuSekarang();
      context.read<SensorCubit>().perbaruiSensor(
            jenis: sensor.jenis,
            nilaiBaru: hasil.nilai,
            lokasiPos: hasil.pos,
            waktu: waktu,
          );
      await _simpanKeHive(
        SensorBencana(
          id: sensor.id,
          jenis: sensor.jenis,
          lokasiPos: hasil.pos,
          nilaiTerkini: hasil.nilai,
          waktuTerakhir: waktu,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembacaan manual berhasil disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AIoT Peringatan Dini'),
        actions: const [ThemeToggleButton()],
      ),
      body: BlocBuilder<SensorCubit, List<SensorBencana>>(
        builder: (context, daftarSensor) {
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: daftarSensor.length,
                  itemBuilder: (context, index) {
                    final sensor = daftarSensor[index];
                    return SensorCard(
                      sensor: sensor,
                      batas: _ambangBatas[sensor.jenis],
                      onSimulasi: () => _simulasiDanSimpanSatu(sensor),
                      onInputManual: () => _tampilkanDialogInputManual(sensor),
                    );
                  },
                ),
              ),
              SensorSummaryBar(
                jumlahSensor: daftarSensor.length,
                simulasiAktif: _simulasiAktif,
                onToggleSimulasi: _toggleSimulasiBerkala,
                onSimpanSemua: _simpanSemuaSensor,
              ),
            ],
          );
        },
      ),
    );
  }
}
