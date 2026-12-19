import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../helpers/hive_helper.dart';
import '../helpers/pengaturan_helper.dart';
import '../models/pembacaan_sensor.dart';
import '../models/sensor_bencana.dart';
import '../widgets/status_siaga_badge.dart';

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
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

  StatusSiaga _hitungStatusSiaga(List<PembacaanSensor> daftarTerurut) {
    if (daftarTerurut.isEmpty) return StatusSiaga.aman;
    final Map<String, PembacaanSensor> terbaruPerJenis = {};
    for (final item in daftarTerurut) {
      terbaruPerJenis.putIfAbsent(item.jenisSensor, () => item);
    }
    final semuaStatus = terbaruPerJenis.entries.map((entry) {
      final jenis = JenisSensor.dariKode(entry.key);
      return jenis.evaluasiStatus(
        entry.value.nilai,
        batas: _ambangBatas[jenis],
      );
    });
    return statusTertinggi(semuaStatus);
  }

  Future<void> _tampilkanDialogKoreksi(PembacaanSensor pembacaan) async {
    final jenis = JenisSensor.dariKode(pembacaan.jenisSensor);
    final controller = TextEditingController(text: pembacaan.nilai.toString());

    final nilaiBaru = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Koreksi ${jenis.label}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Nilai (${jenis.satuan})',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              double.tryParse(controller.text.replaceAll(',', '.')),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (nilaiBaru != null) {
      pembacaan.nilai = nilaiBaru;
      await pembacaan.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<PembacaanSensor>>(
      valueListenable: HiveHelper.instance.box.listenable(),
      builder: (context, box, _) {
        final daftar = box.values.toList()
          ..sort((a, b) => b.id.compareTo(a.id));
        final statusKeseluruhan = _hitungStatusSiaga(daftar);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Sensor'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: StatusSiagaBadge(status: statusKeseluruhan),
                ),
              ),
            ],
          ),
          body: daftar.isEmpty
              ? const Center(
                  child: Text('Belum ada riwayat pembacaan sensor.'),
                )
              : ListView.builder(
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final pembacaan = daftar[index];
                    final jenis = JenisSensor.dariKode(pembacaan.jenisSensor);
                    final status = jenis.evaluasiStatus(
                      pembacaan.nilai,
                      batas: _ambangBatas[jenis],
                    );

                    return Dismissible(
                      key: ValueKey(pembacaan.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) async {
                        await pembacaan.delete();
                      },
                      child: ListTile(
                        title: Text('${jenis.label} (${pembacaan.lokasiPos})'),
                        subtitle:
                            Text('${pembacaan.waktu} • Status: ${status.label}'),
                        trailing: Text(
                          '${pembacaan.nilai} ${jenis.satuan}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _tampilkanDialogKoreksi(pembacaan),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
