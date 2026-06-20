import 'package:flutter/material.dart';
import '../models/holiday_model.dart';
import '../view_models/holiday_view_model.dart';

class HolidayFormView extends StatefulWidget {
  const HolidayFormView({super.key, this.holiday, required this.viewModel});

  final Holiday? holiday;
  final HolidayViewModel viewModel;

  @override
  State<HolidayFormView> createState() => _HolidayFormViewState();
}

class _HolidayFormViewState extends State<HolidayFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();

  bool get _isEditMode => widget.holiday != null;

  @override
  void initState() {
    super.initState();
    
    if (_isEditMode) {
      _nameController.text = widget.holiday!.name;
      _dateController.text = widget.holiday!.date.toIso8601String().split('T').first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();    
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final parsedDate = DateTime.tryParse(_dateController.text);
      if (parsedDate == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Format tanggal tidak valid. Gunakan yyyy-MM-dd.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      bool success;
      if (_isEditMode) {

        success = await widget.viewModel.editHoliday(
          widget.holiday!.id!,
          _nameController.text,
          parsedDate,
          
        );
      } else {
        success = await widget.viewModel.saveHoliday(
          _nameController.text,
          parsedDate,
        );
      }

      if (mounted) {
        String message = success 
            ? (_isEditMode ? 'Libur berhasil diperbarui!' : 'Libur berhasil ditambahkan!')
            : 'Proses gagal';
            
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        
        if (success) {

          Navigator.pop(context); 
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Libur' : 'Input Libur')),
      body: ListenableBuilder(
        
        listenable: widget.viewModel,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _dateController,
                      decoration: const InputDecoration(
                        labelText: 'Date (yyyy-MM-dd)', 
                        border: OutlineInputBorder(),
                        hintText: '2026-06-20',
                      ),
                      validator: (v) => v!.isEmpty ? 'Tanggal tidak boleh kosong' : null,
                    ),
                    const SizedBox(height: 12),
                    widget.viewModel.isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                            child: Text(_isEditMode ? 'Simpan Perubahan' : 'Kirim Libur'),
                          ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}