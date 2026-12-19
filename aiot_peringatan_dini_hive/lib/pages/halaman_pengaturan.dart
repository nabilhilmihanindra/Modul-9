import 'package:flutter/material.dart';
import '../helpers/pengaturan_helper.dart';
import '../models/sensor_bencana.dart';
import '../widgets/primary_button.dart';
import '../widgets/theme_toggle_button.dart';

class HalamanPengaturan extends StatefulWidget {
  const HalamanPengaturan({super.key});

  @override
  State<HalamanPengaturan> createState() => _HalamanPengaturanState();
}

class _HalamanPengaturanState extends State<HalamanPengaturan> {
  final Map<JenisSensor, TextEditingController> _waspadaControllers = {};
  final Map<JenisSensor, TextEditingController> _siagaControllers = {};
  bool _sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    for (final jenis in JenisSensor.values) {
      _waspadaControllers[jenis] = TextEditingController();
      _siagaControllers[jenis] = TextEditingController();
    }
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    final batas = await PengaturanHelper.instance.muatSemuaAmbangBatas();
    if (!mounted) return;
    for (final jenis in JenisSensor.values) {
      final nilai = batas[jenis]!;
      _waspadaControllers[jenis]!.text = nilai.waspada.toString();
      _siagaControllers[jenis]!.text = nilai.siaga.toString();
    }
    setState(() => _sedangMemuat = false);
  }

  Future<void> _simpanSemua() async {
    final Map<JenisSensor, AmbangBatas> dataBaru = {};
    for (final jenis in JenisSensor.values) {
      final waspada = double.tryParse(
        _waspadaControllers[jenis]!.text.replaceAll(',', '.'),
      );
      final siaga = double.tryParse(
        _siagaControllers[jenis]!.text.replaceAll(',', '.'),
      );
      if (waspada == null || siaga == null || waspada >= siaga) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nilai ambang ${jenis.label} tidak valid (Waspada harus < Siaga).',
            ),
          ),
        );
        return;
      }
      dataBaru[jenis] = AmbangBatas(waspada: waspada, siaga: siaga);
    }

    for (final entry in dataBaru.entries) {
      await PengaturanHelper.instance.simpanAmbangBatas(
        entry.key,
        entry.value.waspada,
        entry.value.siaga,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ambang batas status siaga berhasil disimpan.'),
      ),
    );
  }

  Future<void> _resetDefault() async {
    await PengaturanHelper.instance.resetSemua();
    await _muatPengaturan();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ambang batas dikembalikan ke bawaan.')),
    );
  }

  @override
  void dispose() {
    for (final controller in _waspadaControllers.values) {
      controller.dispose();
    }
    for (final controller in _siagaControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Ambang Batas'),
        actions: const [ThemeToggleButton()],
      ),
      body: _sedangMemuat
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...JenisSensor.values.map((jenis) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${jenis.label} (${jenis.satuan})',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _waspadaControllers[jenis],
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Batas Waspada',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _siagaControllers[jenis],
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Batas Siaga',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Simpan Ambang Batas',
                  icon: Icons.save,
                  onPressed: _simpanSemua,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _resetDefault,
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset ke Default'),
                ),
              ],
            ),
    );
  }
}
