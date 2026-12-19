import 'package:hive_flutter/hive_flutter.dart';
import '../models/pembacaan_sensor.dart';

class HiveHelper {
  HiveHelper._internal();
  static final HiveHelper instance = HiveHelper._internal();

  static const String namaBoxPembacaan = 'pembacaanSensorBox';

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PembacaanSensorAdapter());
    }
    if (!Hive.isBoxOpen(namaBoxPembacaan)) {
      await Hive.openBox<PembacaanSensor>(namaBoxPembacaan);
    }
  }

  Box<PembacaanSensor> get box => Hive.box<PembacaanSensor>(namaBoxPembacaan);

  Future<void> simpanPembacaan(PembacaanSensor pembacaan) async {
    await box.put(pembacaan.id, pembacaan);
  }

  List<PembacaanSensor> ambilSemuaTerurutTerbaru() {
    final daftar = box.values.toList();
    daftar.sort((a, b) => b.id.compareTo(a.id));
    return daftar;
  }

  Map<String, PembacaanSensor> ambilTerbaruPerJenis() {
    final Map<String, PembacaanSensor> terbaru = {};
    for (final item in ambilSemuaTerurutTerbaru()) {
      terbaru.putIfAbsent(item.jenisSensor, () => item);
    }
    return terbaru;
  }
}
