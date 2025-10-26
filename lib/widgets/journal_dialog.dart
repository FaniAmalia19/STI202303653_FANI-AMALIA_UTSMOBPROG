// file: lib/widgets/journal_dialog.dart

// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p; // Alias 'p'

class JournalDialog extends StatefulWidget {
  final JournalEntry? entry;
  final Function(JournalEntry) onSave;

  const JournalDialog({Key? key, this.entry, required this.onSave})
      : super(key: key);

  @override
  State<JournalDialog> createState() => _JournalDialogState();
}

class _JournalDialogState extends State<JournalDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late DateTime _selectedDate;
  XFile? _pickedImage; // File gambar dari image_picker

  bool _isEditMode = false;
  String? _existingImagePath;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.entry != null;

    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _contentController = TextEditingController(
      text: widget.entry?.content ?? '',
    );
    _selectedDate = widget.entry?.date ?? DateTime.now();
    _existingImagePath = widget.entry?.imagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // --- Wajib UTS: image_picker ---
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      setState(() {
        _pickedImage = image;
        _existingImagePath = null; // Hapus gambar lama jika ada
      });
    } catch (e) {
      debugPrint("Gagal mengambil gambar: $e");
    }
  }

  void _removeImage() {
    setState(() {
      _pickedImage = null;
      _existingImagePath = null;
    });
  }

  // --- Wajib UTS: DatePicker & TimePicker ---
  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  // --- Logika Simpan ---
  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      String? finalImagePath;

      // 1. Cek jika ada gambar baru
      if (_pickedImage != null) {
        // Salin gambar ke folder aplikasi
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = p.basename(_pickedImage!.path);
        final savedImage = await File(
          _pickedImage!.path,
        ).copy(p.join(appDir.path, fileName));
        finalImagePath = savedImage.path;
      } else if (_existingImagePath != null) {
        // 2. Jika tidak ada gambar baru, pakai gambar lama
        finalImagePath = _existingImagePath;
      }
      // 3. Jika _pickedImage == null dan _existingImagePath == null,
      //    maka finalImagePath akan jadi null (tidak ada gambar)

      final entry = JournalEntry(
        id: widget.entry?.id ??
            const Uuid().v4(), // Buat ID baru atau pakai yg lama
        title: _titleController.text,
        content: _contentController.text,
        date: _selectedDate,
        imagePath: finalImagePath,
      );
      widget.onSave(entry);
    }
  }

  Widget _buildImagePreview() {
    if (_pickedImage != null) {
      // Tampilkan gambar baru yang dipilih
      return Image.file(File(_pickedImage!.path), fit: BoxFit.cover);
    }
    if (_existingImagePath != null) {
      // Tampilkan gambar lama (mode edit)
      return Image.file(File(_existingImagePath!), fit: BoxFit.cover);
    }
    // Tampilkan placeholder
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(LucideIcons.image, size: 48, color: Colors.grey),
        Text("Pilih Gambar", style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Glassmorphism untuk dialog
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 9, sigmaY: 8),
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditMode ? 'Edit Journal' : 'Journal Baru',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // --- Input Judul ---
                    TextFormField(
                      controller: _titleController,
                      decoration: _inputDecoration('Judul Cerita'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // --- Input Konten ---
                    TextFormField(
                      controller: _contentController,
                      decoration: _inputDecoration('Isi Cerita...'),
                      maxLines: 5,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Isi wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // --- Pilihan Tanggal & Waktu ---
                    GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.calendar,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              DateFormat(
                                'EEEE, d MMM yyyy, HH:mm',
                                'id_ID',
                              ).format(_selectedDate),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- Pilihan Gambar ---
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _buildImagePreview(),
                            ),
                          ),
                          Center(
                            child: IconButton(
                              icon: const Icon(
                                LucideIcons.upload,
                                color: Colors.white,
                                size: 32,
                              ),
                              onPressed: _pickImage,
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    const Color.fromARGB(199, 255, 255, 255)
                                        .withOpacity(0.3),
                              ),
                            ),
                          ),
                          if (_pickedImage != null ||
                              _existingImagePath != null)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                icon: const Icon(
                                  LucideIcons.x,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                onPressed: _removeImage,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Tombol Simpan ---
                    ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white.withOpacity(0.7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.purple, width: 2),
      ),
    );
  }
}
