import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/employee_model.dart';
import '../view_models/report_view_model.dart';
import '../view_models/employee_view_model.dart';

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  // 1. Set default tanggal ke bulan berjalan saat ini
  DateTime _selectedDate = DateTime.now();
  
  // 2. Set default ke null agar otomatis memilih "Semua Karyawan" (All) di awal
  int? _selectedEmployeeId; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ambil data karyawan terlebih dahulu untuk mengisi dropdown list
      Provider.of<EmployeeViewModel>(context, listen: false).loadEmployees();
      // Panggil laporan default (Semua Karyawan pada bulan ini)
      _fetchReport();
    });
  }

  void _fetchReport() {
    final formattedMonth = DateFormat('yyyy-MM').format(_selectedDate);
    Provider.of<ReportViewModel>(context, listen: false).getReports(
      month: formattedMonth,
      employeeId: _selectedEmployeeId, // Mengirim null jika "Semua Karyawan" dipilih
    );
  }

  // Fungsi memunculkan DatePicker khusus Bulan & Tahun
  Future<void> _selectMonthYear(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: "PILIH BULAN & TAHUN",
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _fetchReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final employeeViewModel = Provider.of<EmployeeViewModel>(context);
    final reportViewModel = Provider.of<ReportViewModel>(context);
    final List<Employee> employees = employeeViewModel.employees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Rekap Absensi'),
        elevation: 0,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // PANEL FILTER (Bulan & Karyawan)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Filter 1: DatePicker untuk Bulan & Tahun
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Bulan & Tahun:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ElevatedButton.icon(
                          onPressed: () => _selectMonthYear(context),
                          icon: const Icon(Icons.calendar_month),
                          label: Text(DateFormat('MMMM yyyy').format(_selectedDate)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade50,
                            foregroundColor: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Filter 2: Dropdown Karyawan (Default: Semua Karyawan)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Pilih Karyawan:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int?>(
                          value: _selectedEmployeeId, // Nilai default awal adalah null ("Semua Karyawan")
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          // Menggunakan fungsi anonim langsung agar pembuatan list item aman dari duplikasi ID
                          items: () {
                            List<DropdownMenuItem<int?>> dropdownItems = [];

                            // Opsi Pertama: Nilai Default "Semua Karyawan" dengan value null
                            dropdownItems.add(
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text("Semua Karyawan (All)"),
                              ),
                            );

                            // Set untuk mengamankan agar tidak ada duplikasi ID dari response API pegawai
                            final trackedIds = <int>{};

                            // Memasukkan list karyawan dari API ke dalam Dropdown
                            for (var emp in employees) {
                              if (emp.id != null && !trackedIds.contains(emp.id)) {
                                trackedIds.add(emp.id!);
                                dropdownItems.add(
                                  DropdownMenuItem<int?>(
                                    value: emp.id, // Menyimpan id berupa int
                                    child: Text(emp.name ?? 'Tanpa Nama'),
                                  ),
                                );
                              }
                            }
                            return dropdownItems;
                          }(),
                          onChanged: (int? newValue) {
                            setState(() {
                              _selectedEmployeeId = newValue; // Bisa berubah menjadi integer ID atau null (All)
                            });
                            _fetchReport(); // Otomatis trigger hit endpoint API laporan baru
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // TAMPILAN RESPONS DATA DARI API
            Expanded(
              child: reportViewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : reportViewModel.errorMessage.isNotEmpty
                      ? Center(child: Text(reportViewModel.errorMessage, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))
                      : reportViewModel.reportData == null || reportViewModel.reportData!.data.isEmpty
                          ? const Center(child: Text("Tidak ada data laporan untuk pencarian ini.", style: TextStyle(color: Colors.grey)))
                          : ListView.builder(
                              itemCount: reportViewModel.reportData!.data.length,
                              itemBuilder: (context, index) {
                                final report = reportViewModel.reportData!.data[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  child: ExpansionTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue.shade100,
                                      child: Text(
                                        report.name.isNotEmpty ? report.name.substring(0, 1).toUpperCase() : '?',
                                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    title: Text(report.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text("${report.code} - ${report.position}"),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: GridView.count(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          crossAxisCount: 5,
                                          mainAxisSpacing: 6,
                                          crossAxisSpacing: 6,
                                          children: [
                                            _buildStatBox("Hadir", report.present, Colors.green),
                                            _buildStatBox("Sakit", report.sick, Colors.orange),
                                            _buildStatBox("Izin", report.permission, Colors.blue),
                                            _buildStatBox("Cuti", report.leave, Colors.purple),
                                            _buildStatBox("Alfa", report.absent, Colors.red),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget box indikator status absensi
  Widget _buildStatBox(String label, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}