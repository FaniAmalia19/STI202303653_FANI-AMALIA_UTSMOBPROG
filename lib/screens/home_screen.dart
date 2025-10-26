// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/screens/calendar_view_tab.dart';
import 'package:personal_journal/screens/gallery_tab.dart';
import 'package:personal_journal/screens/journal_list_tab.dart';
import 'package:personal_journal/screens/settings_tab.dart';
import 'package:personal_journal/screens/stats_tab.dart';
import 'package:personal_journal/widgets/journal_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE ---
  List<JournalEntry> _entries = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  // --- Kunci untuk SharedPreferences ---
  static const String _prefsKey = 'journalEntries';

  @override
  void initState() {
    super.initState();
    _loadEntries(); // Muat data saat aplikasi dibuka
  }

  // --- LOGIKA CRUD (Create, Read, Update, Delete) ---

  // READ: Memuat data dari SharedPreferences
  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoading = true;
    });

    try {
      final String? entriesString = prefs.getString(_prefsKey);
      if (entriesString != null) {
        _entries = JournalEntry.decode(entriesString);
      }
    } catch (e) {
      // Jika data korup, hapus data lama
      await prefs.remove(_prefsKey);
      _entries = [];
    }

    // Urutkan dari terbaru ke terlama
    _entries.sort((a, b) => b.date.compareTo(a.date));

    setState(() {
      _isLoading = false;
    });
  }

  // Helper untuk menyimpan data ke SharedPreferences
  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final String entriesString = JournalEntry.encode(_entries);
    await prefs.setString(_prefsKey, entriesString);
    _loadEntries(); // Muat ulang dan urutkan
  }

  // CREATE / UPDATE
  void _saveEntry(JournalEntry entry) {
    setState(() {
      // Cek apakah ini entri baru atau update
      final index = _entries.indexWhere((e) => e.id == entry.id);
      if (index >= 0) {
        // Ini UPDATE
        _entries[index] = entry;
      } else {
        // Ini CREATE
        _entries.add(entry);
      }
    });
    _saveEntries();
    Navigator.of(context).pop(); // Tutup dialog
  }

  // DELETE
  Future<void> _deleteEntry(String id) async {
    // Hapus juga file gambar jika ada
    final entry = _entries.firstWhere((e) => e.id == id);
    if (entry.imagePath != null) {
      try {
        final file = File(entry.imagePath!);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        debugPrint("Gagal hapus file: $e");
      }
    }

    setState(() {
      _entries.removeWhere((entry) => entry.id == id);
    });
    await _saveEntries();
  }

  // --- Menampilkan Dialog (Wajib UTS: image_picker, Date/Time Picker) ---
  void _showJournalDialog({JournalEntry? entry}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return JournalDialog(entry: entry, onSave: _saveEntry);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Daftar nama menu sesuai index
    final List<String> menuTitles = [
      'Personal Journal',
      'Kalender',
      'Galeri',
      'Statistik',
      'Pengaturan',
    ];

    // Daftar semua halaman/tab
    final List<Widget> tabs = [
      JournalListTab(
        entries: _entries,
        onEdit: (entry) => _showJournalDialog(entry: entry),
        onDelete: _deleteEntry,
      ),
      CalendarViewTab(entries: _entries),
      GalleryTab(entries: _entries),
      StatsTab(entries: _entries),
      SettingsTab(entries: _entries),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      // --- Properti yang sudah ada ---
      extendBody: true,
      extendBodyBehindAppBar: true,
      // --- AppBar dengan efek glassmorphism ---
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              title: Text(
                menuTitles[_currentIndex],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent.withOpacity(0.25),
              elevation: 0,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.4),
                      Colors.pink.withOpacity(0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      // --- Latar Belakang Glassmorphism (Blur) - DIPERBAIKI ---

      body: Stack(
        children: [
          // 1. Background dengan Blur (Layer paling bawah)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
              child: Image.asset(
                'assets/images/background.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Overlay cerah semi-transparan
          /*Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          */
          // 3. Konten Halaman (TIDAK ter-blur)
          SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    child: IndexedStack(
                      key: ValueKey<int>(_currentIndex),
                      index: _currentIndex,
                      children: tabs,
                    ),
                  ),
          ),
        ],
      ),

      // --- Tombol Aksi (Wajib UTS: FloatingActionButton) ---
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showJournalDialog(),
        backgroundColor: Colors.purple.shade400,
        foregroundColor: Colors.white,
        child: const Icon(LucideIcons.plus),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // --- Navigasi Bawah (Bottom Tab Bar) ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: BottomAppBar(
              shape: const CircularNotchedRectangle(),
              notchMargin: 8.0,
              color: Colors.white.withOpacity(0.9),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavItem(Icons.home, 'Home', 0),
                    _buildNavItem(LucideIcons.calendar, 'Kalender', 1),
                    _buildNavItem(LucideIcons.image, 'Galeri', 2),
                    _buildNavItem(Icons.bar_chart, 'Statistik', 3),
                    _buildNavItem(Icons.settings, 'Pengaturan', 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper untuk membuat item navigasi
  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 1.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.purple.withOpacity(0.12)
                      : const Color.fromARGB(113, 199, 197, 197),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isSelected
                      ? Colors.purple.shade600
                      : Colors.grey.shade600,
                  size: 22,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected
                      ? Colors.purple.shade600
                      : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
