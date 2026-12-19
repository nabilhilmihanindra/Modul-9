enum StatusSiaga {
  aman('Aman'),
  waspada('Waspada'),
  siaga('Siaga');

  final String label;
  const StatusSiaga(this.label);
}

class AmbangBatas {
  final double waspada;
  final double siaga;

  const AmbangBatas({
    required this.waspada,
    required this.siaga,
  });
}

enum JenisSensor {
  ketinggianAir('ketinggian_air', 'Ketinggian Air', 'cm', 100.0, 150.0),
  pergeseranTanah('pergeseran_tanah', 'Pergeseran Tanah', 'mm', 4.0, 8.0),
  curahHujan('curah_hujan', 'Curah Hujan', 'mm/jam', 35.0, 70.0);

  final String kode;
  final String label;
  final String satuan;
  final double defaultWaspada;
  final double defaultSiaga;

  const JenisSensor(
    this.kode,
    this.label,
    this.satuan,
    this.defaultWaspada,
    this.defaultSiaga,
  );

  static JenisSensor dariKode(String kode) {
    return JenisSensor.values.firstWhere(
      (e) => e.kode == kode,
      orElse: () => JenisSensor.ketinggianAir,
    );
  }

  StatusSiaga evaluasiStatus(double nilai, {AmbangBatas? batas}) {
    final waspada = batas?.waspada ?? defaultWaspada;
    final siaga = batas?.siaga ?? defaultSiaga;
    if (nilai >= siaga) return StatusSiaga.siaga;
    if (nilai >= waspada) return StatusSiaga.waspada;
    return StatusSiaga.aman;
  }
}

StatusSiaga statusTertinggi(Iterable<StatusSiaga> daftarStatus) {
  if (daftarStatus.contains(StatusSiaga.siaga)) return StatusSiaga.siaga;
  if (daftarStatus.contains(StatusSiaga.waspada)) return StatusSiaga.waspada;
  return StatusSiaga.aman;
}

class SensorBencana {
  final String id;
  final JenisSensor jenis;
  final String lokasiPos;
  double nilaiTerkini;
  String waktuTerakhir;

  SensorBencana({
    required this.id,
    required this.jenis,
    required this.lokasiPos,
    required this.nilaiTerkini,
    required this.waktuTerakhir,
  });

  SensorBencana copyWith({
    double? nilaiTerkini,
    String? waktuTerakhir,
  }) {
    return SensorBencana(
      id: id,
      jenis: jenis,
      lokasiPos: lokasiPos,
      nilaiTerkini: nilaiTerkini ?? this.nilaiTerkini,
      waktuTerakhir: waktuTerakhir ?? this.waktuTerakhir,
    );
  }
}
