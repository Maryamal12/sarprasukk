class Pengaduan {
  int? id;
  String kode;
  String nis;
  String kategori;
  String ruang;
  String kelas;
  String deskripsi;
  String status;
  String? tanggal;

  Pengaduan({
    this.id,
    required this.kode,
    required this.nis,
    required this.kategori,
    required this.ruang,
    required this.kelas,
    required this.deskripsi,
    required this.status,
    this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode': kode,
      'nis': nis,
      'kategori': kategori,
      'ruang': ruang,
      'kelas': kelas,
      'deskripsi': deskripsi,
      'status': status,
      'tanggal': tanggal,
    };
  }
}
