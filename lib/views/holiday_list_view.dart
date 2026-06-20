import 'package:flutter/material.dart';
import '../view_models/holiday_view_model.dart';
import 'holiday_form_view.dart';

class HolidayListView extends StatefulWidget {
  const HolidayListView({super.key});

  @override
  State<HolidayListView> createState() => _HolidayListViewState();
}

class _HolidayListViewState extends State<HolidayListView> {
  final HolidayViewModel _viewModel = HolidayViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.loadHolidays();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Hari Libur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _viewModel.loadHolidays(),
          )
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading && _viewModel.holidays.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.errorMessage.isNotEmpty && _viewModel.holidays.isEmpty) {
            return Center(child: Text(_viewModel.errorMessage));
          }

          if (_viewModel.holidays.isEmpty) {
            return const Center(child: Text('Tidak ada data hari libur.'));
          }

          return ListView.builder(
            itemCount: _viewModel.holidays.length,
            itemBuilder: (context, index) {
              final holiday = _viewModel.holidays[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.calendar_today)),

                  title: Text(holiday.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Tanggal: ${holiday.date}'),
                  isThreeLine: false,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Edit
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.amber),
                        onPressed: () {
                          Navigator.push(
                            context,
                              MaterialPageRoute(
                              builder: (_) => HolidayFormView(holiday: holiday, viewModel: _viewModel),
                            ),
                          );
                        },
                      ),
                      // Tombol Hapus
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          if (holiday.id != null) {
                            bool del = await _viewModel.deleteHoliday(holiday.id!);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(del ? 'Berhasil menghapus' : 'Gagal menghapus')),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Floating Action Button untuk Tambah Data Baru
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HolidayFormView(viewModel: _viewModel),
            ),
          );
        },
      ),
    );
  }
}