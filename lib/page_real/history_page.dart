import 'package:flutter/material.dart';
import '../service/pengaduaan_sc.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final searchController = TextEditingController();
  List<Map<String, dynamic>> allData = [];
  List<Map<String, dynamic>> filteredData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    try {
      final data = await PengaduanService().getAllPengaduan();
      if (!mounted) return;
      setState(() {
        allData = data;
        filteredData = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error loading data')),
      );
    }
  }

  void filterData(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredData = allData;
      });
      return;
    }

    final lowercaseQuery = query.toLowerCase();
    setState(() {
      filteredData = allData.where((item) {
        final kode = (item['kode'] ?? '').toString().toLowerCase();
        final nis = (item['nis'] ?? '').toString().toLowerCase();
        final kelas = (item['kelas'] ?? '').toString().toLowerCase();
        final kategori = (item['kategori'] ?? '').toString().toLowerCase();
        final ruang = (item['ruang'] ?? '').toString().toLowerCase();
        final deskripsi = (item['deskripsi'] ?? '').toString().toLowerCase();

        return kode.contains(lowercaseQuery) ||
            nis.contains(lowercaseQuery) ||
            kelas.contains(lowercaseQuery) ||
            kategori.contains(lowercaseQuery) ||
            ruang.contains(lowercaseQuery) ||
            deskripsi.contains(lowercaseQuery);
      }).toList();
    });
  }

  String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return '✅';
      case 'menunggu':
        return '⏳';
      case 'diproses':
        return '🔄';
      default:
        return '❓';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pengaduan Siswa'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: filterData,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan NIS, Kode, Kelas, atau Kategori...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          filterData('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredData.isEmpty
                    ? Center(
                        child: Text(
                          searchController.text.isEmpty
                              ? 'Belum ada data pengaduan'
                              : 'Tidak ada data yang sesuai',
                          style: const TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) {
                          final item = filteredData[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: Text(
                                getStatusColor(item['status'] ?? ''),
                                style: const TextStyle(fontSize: 20),
                              ),
                              title: Text("Kode: ${item['kode']}"),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("NIS: ${item['nis']}"),
                                  Text("Kategori: ${item['kategori']}"),
                                  Text("Ruang: ${item['ruang']} - Kelas: ${item['kelas']}"),
                                  Text(
                                    "Status: ${item['status']}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: item['status'].toLowerCase() ==
                                              'selesai'
                                          ? Colors.green
                                          : item['status'].toLowerCase() ==
                                                  'diproses'
                                              ? Colors.orange
                                              : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text("Detail Pengaduan ${item['kode']}"),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text("Kode: ${item['kode']}"),
                                          const SizedBox(height: 8),
                                          Text("NIS: ${item['nis']}"),
                                          const SizedBox(height: 8),
                                          Text("Kategori: ${item['kategori']}"),
                                          const SizedBox(height: 8),
                                          Text("Ruang: ${item['ruang']}"),
                                          const SizedBox(height: 8),
                                          Text("Kelas: ${item['kelas']}"),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Deskripsi:',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(item['deskripsi'] ?? '-'),
                                          const SizedBox(height: 8),
                                          Text(
                                            "Status: ${item['status']}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: item['status']
                                                          .toLowerCase() ==
                                                      'selesai'
                                                  ? Colors.green
                                                  : Colors.grey,
                                            ),
                                          ),
                                          if (item['tanggapan'] != null &&
                                              item['tanggapan']
                                                  .toString()
                                                  .isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Text(
                                              'Tanggapan Admin:',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(item['tanggapan'] ?? '-'),
                                          ],
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: const Text('Tutup'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
