import 'package:flutter/material.dart';
import '../service/pengaduaan_sc.dart';
import 'umpan_balik_aspirasi_page.dart';
// import '../model/pengaduan.dart';

class PengaduanMasukAdminPage extends StatefulWidget {
  const PengaduanMasukAdminPage({super.key});

  @override
  State<PengaduanMasukAdminPage> createState() =>
      _PengaduanMasukAdminPageState();
}

class _PengaduanMasukAdminPageState extends State<PengaduanMasukAdminPage> {
  List pengaduanMasuk = [];
  List filteredPengaduan = [];
  bool loading = true;

  TextEditingController searchController = TextEditingController();
  String? selectedKategori;
  String? selectedMonth;
  String? selectedYear;

  final List<String> kategoriOptions = ['Kursi', 'Meja', 'Proyektor'];
  final List<String> monthOptions = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final PengaduanService service = PengaduanService();

  @override
  void initState() {
    super.initState();
    fetchPengaduanMasuk();
  }

  // ================= AMBIL DATA DARI SQFLITE =================
  Future<void> fetchPengaduanMasuk() async {
    List<Map<String, dynamic>> result = await service.getByStatus('menunggu');

    if (!mounted) return;
    setState(() {
      pengaduanMasuk = result;
      filteredPengaduan = pengaduanMasuk;
      loading = false;
    });
  }

  // ================= SEARCH =================
  void searchPengaduan(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredPengaduan = pengaduanMasuk.where((item) {
        // Text search
        bool matchesText =
            item['kode'].toString().toLowerCase().contains(q) ||
            item['nis'].toString().toLowerCase().contains(q) ||
            item['kategori'].toString().toLowerCase().contains(q) ||
            item['ruang'].toString().toLowerCase().contains(q) ||
            item['kelas'].toString().toLowerCase().contains(q) ||
            item['deskripsi'].toString().toLowerCase().contains(q);

        // Kategori filter
        bool matchesKategori =
            selectedKategori == null ||
            item['kategori'].toString() == selectedKategori;

        // Date/Month filter
        bool matchesDate = true;
        if (selectedMonth != null || selectedYear != null) {
          try {
            String tanggal = item['tanggal']?.toString() ?? '';
            if (tanggal.isNotEmpty) {
              List<String> parts = tanggal.split('-');
              if (parts.length >= 2) {
                String year = parts[0];
                String month = parts[1].padLeft(2, '0');

                if (selectedYear != null && year != selectedYear) {
                  matchesDate = false;
                }
                if (selectedMonth != null) {
                  int monthIndex = monthOptions.indexOf(selectedMonth!) + 1;
                  if (month != monthIndex.toString().padLeft(2, '0')) {
                    matchesDate = false;
                  }
                }
              }
            }
          } catch (e) {
            debugPrint('Error parsing date: $e');
          }
        }

        return matchesText && matchesKategori && matchesDate;
      }).toList();
    });
  }

  // ================= UPDATE KE DIPROSES =================
  Future<void> prosesPengaduan(String kode) async {
    await service.updateStatus(kode, 'diproses');
    await fetchPengaduanMasuk();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Pengaduan diproses')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaduan Masuk (Admin)'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // FILTER OPTIONS
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Filter',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Kategori Filter
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: const Text('Kategori'),
                              value: selectedKategori,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua Kategori'),
                                ),
                                ...kategoriOptions.map(
                                  (k) => DropdownMenuItem(
                                    value: k,
                                    child: Text(k),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => selectedKategori = value);
                                searchPengaduan(searchController.text);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Month Filter
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: const Text('Bulan'),
                              value: selectedMonth,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua Bulan'),
                                ),
                                ...monthOptions.map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => selectedMonth = value);
                                searchPengaduan(searchController.text);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Year Filter
                      DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Tahun'),
                        value: selectedYear,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Semua Tahun'),
                          ),
                          const DropdownMenuItem(
                            value: '2024',
                            child: Text('2024'),
                          ),
                          const DropdownMenuItem(
                            value: '2025',
                            child: Text('2025'),
                          ),
                          const DropdownMenuItem(
                            value: '2026',
                            child: Text('2026'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => selectedYear = value);
                          searchPengaduan(searchController.text);
                        },
                      ),
                    ],
                  ),
                ),

                // SEARCH BAR
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: searchController,
                    onChanged: searchPengaduan,
                    decoration: InputDecoration(
                      hintText: 'Cari pengaduan...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // LIST DATA
                Expanded(
                  child: filteredPengaduan.isEmpty
                      ? const Center(child: Text('Data tidak ditemukan'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filteredPengaduan.length,
                          itemBuilder: (context, index) {
                            final item = filteredPengaduan[index];

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['kode'],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text('NIS : ${item['nis']}'),
                                    Text('Kategori : ${item['kategori']}'),
                                    Text('Ruang : ${item['ruang']}'),
                                    Text('Kelas : ${item['kelas']}'),
                                    Text('Isi : ${item['deskripsi']}'),
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextButton.icon(
                                            icon: const Icon(Icons.visibility),
                                            label: const Text('REVIEW'),
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    UmpanBalikAspirasiPage(
                                                      kode: item['kode'],
                                                      initialData: item,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton.icon(
                                            icon: const Icon(Icons.autorenew),
                                            label: const Text('PROSES'),
                                            onPressed: () =>
                                                prosesPengaduan(item['kode']),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
