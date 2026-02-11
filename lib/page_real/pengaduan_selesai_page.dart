import 'package:flutter/material.dart';
import '../service/pengaduaan_sc.dart';
// import '../model/pengaduan.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PengaduanSelesaiPage extends StatefulWidget {
  const PengaduanSelesaiPage({super.key});

  @override
  State<PengaduanSelesaiPage> createState() => _PengaduanSelesaiPageState();
}

class _PengaduanSelesaiPageState extends State<PengaduanSelesaiPage> {
  List data = [];
  List filteredData = [];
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
    fetchPengaduanSelesai();
  }

  // ================= AMBIL DATA SELESAI =================
  Future<void> fetchPengaduanSelesai() async {
    List<Map<String, dynamic>> result = await service.getByStatus('selesai');

    setState(() {
      data = result;
      filteredData = data;
      loading = false;
    });
  }

  // ================= SEARCH =================
  void searchPengaduan(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredData = data.where((item) {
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

  Future<void> cetakLaporanPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        orientation:
            pw.PageOrientation.landscape, // Landscape agar muat banyak kolom
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Laporan Pengaduan Selesai',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headers: ['Kode', 'Tanggal', 'Kategori', 'Ruang', 'Deskripsi'],
              data: filteredData.map((item) {
                return [
                  item['kode'].toString(),
                  item['tanggal']?.toString() ?? '-',
                  item['kategori'].toString(),
                  item['ruang'].toString(),
                  item['deskripsi'].toString(),
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Pengaduan_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaduan Selesai'), centerTitle: true),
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
                  child: filteredData.isEmpty
                      ? const Center(child: Text('Data tidak ditemukan'))
                      : ListView.builder(
                          itemCount: filteredData.length,
                          itemBuilder: (context, i) {
                            final item = filteredData[i];

                            return Card(
                              margin: const EdgeInsets.all(8),
                              child: ListTile(
                                title: Text(
                                  item['kode'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Tanggal: ${item['tanggal'] ?? '_'}"),
                                    Text("Kategori: ${item['kategori']}"),
                                    Text("Ruang: ${item['ruang']}"),
                                    Text("Kelas: ${item['kelas']}"),
                                    const SizedBox(height: 4),
                                    Text(item['deskripsi']),
                                    const SizedBox(height: 8),
                                    if (item['tanggapan'] != null &&
                                        item['tanggapan'].toString().isNotEmpty)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Pendapat Admin:',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(item['tanggapan']),
                                        ],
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
      // ... penutup Column atau body
      floatingActionButton: FloatingActionButton(
        onPressed: () => cetakLaporanPDF(),
        backgroundColor: Colors.redAccent,
        child: const Icon(Icons.print),
      ),
    );
  }
}
