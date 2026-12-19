import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/sensor_bencana.dart';

class SensorCubit extends Cubit<List<SensorBencana>> {
  final _random = Random();

  SensorCubit()
      : super([
          SensorBencana(
            id: 's1',
            jenis: JenisSensor.ketinggianAir,
            lokasiPos: 'Pos Bendung Katulampa',
            nilaiTerkini: 85.0,
            waktuTerakhir: 'Belum tercatat',
          ),
          SensorBencana(
            id: 's2',
            jenis: JenisSensor.pergeseranTanah,
            lokasiPos: 'Pos Tebing Cisarua',
            nilaiTerkini: 1.8,
            waktuTerakhir: 'Belum tercatat',
          ),
          SensorBencana(
            id: 's3',
            jenis: JenisSensor.curahHujan,
            lokasiPos: 'Pos Stasiun Puncak',
            nilaiTerkini: 18.5,
            waktuTerakhir: 'Belum tercatat',
          ),
        ]);

  void perbaruiSensor({
    required JenisSensor jenis,
    required double nilaiBaru,
    required String lokasiPos,
    required String waktu,
  }) {
    final daftar = state.map((sensor) {
      if (sensor.jenis == jenis) {
        return SensorBencana(
          id: sensor.id,
          jenis: sensor.jenis,
          lokasiPos: lokasiPos,
          nilaiTerkini: nilaiBaru,
          waktuTerakhir: waktu,
        );
      }
      return sensor;
    }).toList();
    emit(daftar);
  }

  SensorBencana simulasikanSatuSensor(JenisSensor jenis) {
    final sekarang =
        DateTime.now().toIso8601String().substring(0, 19).replaceFirst('T', ' ');
    final double nilaiAcak;
    switch (jenis) {
      case JenisSensor.ketinggianAir:
        nilaiAcak =
            double.parse((60 + _random.nextDouble() * 140).toStringAsFixed(1));
      case JenisSensor.pergeseranTanah:
        nilaiAcak =
            double.parse((0.5 + _random.nextDouble() * 12).toStringAsFixed(2));
      case JenisSensor.curahHujan:
        nilaiAcak =
            double.parse((5 + _random.nextDouble() * 95).toStringAsFixed(1));
    }

    final target = state.firstWhere((s) => s.jenis == jenis);
    perbaruiSensor(
      jenis: jenis,
      nilaiBaru: nilaiAcak,
      lokasiPos: target.lokasiPos,
      waktu: sekarang,
    );
    return state.firstWhere((s) => s.jenis == jenis);
  }
}
