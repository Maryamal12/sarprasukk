// class AspirasiData {
//   // Menyimpan seluruh data aspirasi (dipakai siswa & admin)
//   static List<Map<String, dynamic>> listAspirasi = [];

//   // Tambah aspirasi dari siswa
//   static void tambahAspirasi({
//     required String judul,
//     required String nis,
//     required String isi,
//   }) {
//     listAspirasi.add({
//       'judul': judul,
//       'nis': nis,
//       'isi': isi,

//       'status': 'Menunggu', // status awal
//       'tanggapan': null,    // belum ada umpan balik admin
//       'tanggal': DateTime.now(),
//     });
//   }

//   // Admin memberi umpan balik
//   static void beriTanggapan({
//     required int index,
//     required String tanggapan,
//   }) {
//     if (index >= 0 && index < listAspirasi.length) {
//       listAspirasi[index]['tanggapan'] = tanggapan;
//       listAspirasi[index]['status'] = 'Sudah Ditanggapi';
//     }
//   }

//   // Ambil semua aspirasi
//   static List<Map<String, dynamic>> getAllAspirasi() {
//     return listAspirasi;
//   }

//   // Hapus aspirasi (opsional, untuk admin)
//   static void hapusAspirasi(int index) {
//     if (index >= 0 && index < listAspirasi.length) {
//       listAspirasi.removeAt(index);
//     }
//   }
// }
