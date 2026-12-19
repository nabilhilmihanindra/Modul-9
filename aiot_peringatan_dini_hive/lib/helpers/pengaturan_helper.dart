import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensor_bencana.dart';

class PengaturanHelper {
  PengaturanHelper._internal();
  static final PengaturanHelper instance = PengaturanHelper._internal();

  static String _kunciWaspada(JenisSensor jenis) => 'waspada_${jenis.kode}';
  static String _kunciSiaga(JenisSensor jenis) => 'siaga_${jenis.kode}';

  Future<Map<JenisSensor, AmbangBatas>> muatSemuaAmbangBatas() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<JenisSensor, AmbangBatas> hasil = {};
    for (final jenis in JenisSensor.values) {
      hasil[jenis] = AmbangBatas(
        waspada: prefs.getDouble(_kunciWaspada(jenis)) ?? jenis.defaultWaspada,
        siaga: prefs.getDouble(_kunciSiaga(jenis)) ?? jenis.defaultSiaga,
      );
    }
    return hasil;
  }

  Future<void> simpanAmbangBatas(
    JenisSensor jenis,
    double waspada,
    double siaga,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kunciWaspada(jenis), waspada);
    await prefs.setDouble(_kunciSiaga(jenis), siaga);
  }

  Future<void> resetSemua() async {
    final prefs = await SharedPreferences.getInstance();
    for (final jenis in JenisSensor.values) {
      await prefs.remove(_kunciWaspada(jenis));
      await prefs.remove(_kunciSiaga(jenis));
    }
  }
}
