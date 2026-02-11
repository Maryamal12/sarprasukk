import 'package:flutter/material.dart';
import '../service/pengaduaan_sc.dart';

class LaporanAspirasiPage extends StatefulWidget {
  const LaporanAspirasiPage({super.key});

  @override
  State<LaporanAspirasiPage> createState() => _LaporanAspirasiPageState();
}

class _LaporanAspirasiPageState extends State<LaporanAspirasiPage> {
  final PengaduanService service = PengaduanService();
  List<Map<String, dynamic>> allData = [];
  List<Map<String, dynamic>> filteredData = [];

  String filterKategori = 'Semua';
  String filterBulan = 'Semua';

  @override
  void initState() {
    super.initState();
    loadLaporan();
  }

  Future<void> loadLaporan() async {
    final data = await service.getAllPengaduan();
    setState(() {
      allData = data;
      filteredData = data;
    });
  }

  void applyFilter() {
    setState(() {
      filteredData = allData.where((item) {
        bool matchKategori = filterKategori == 'Semua' || item['kategori'] == filterKategori;
        
        // Cek bulan dari string tanggal YYYY-MM-DD
        String bulanItem = item['tanggal'] != null ? item['tanggal'].split('-')[1] : '';
        bool matchBulan = filterBulan == 'Semua' || bulanItem == filterBulan;

        return matchKategori && matchBulan;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Keseluruhan')),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[200],
            child: Row(
              children: [
                // Filter Kategori
                Expanded(
                  child: DropdownButton<String>(
                    value: filterKategori,
                    isExpanded: true,
                    items: ['Semua', 'Kursi', 'Meja', 'Proyektor'].map((e) => 
                      DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) {
                      filterKategori = v!;
                      applyFilter();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                // Filter Bulan
                Expanded(
                  child: DropdownButton<String>(
                    value: filterBulan,
                    isExpanded: true,
                    hint: const Text('Bulan'),
                    items: [
                      const DropdownMenuItem(value: 'Semua', child: Text('Semua Bulan')),
                      const DropdownMenuItem(value: '01', child: Text('Januari')),
                      const DropdownMenuItem(value: '02', child: Text('Februari')),
                      const DropdownMenuItem(value: '05', child: Text('Mei')), // Contoh
                      // Tambahkan bulan lainnya...
                    ],
                    onChanged: (v) {
                      filterBulan = v!;
                      applyFilter();
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // List Section
          Expanded(
            child: filteredData.isEmpty
                ? const Center(child: Text('Tidak ada data ditemukan'))
                : ListView.builder(
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      final item = filteredData[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.assignment),
                          title: Text("${item['kode']} - ${item['kategori']}"),
                          subtitle: Text("Tgl: ${item['tanggal']}\nStatus: ${item['status']}"),
                          trailing: const Icon(Icons.chevron_right),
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