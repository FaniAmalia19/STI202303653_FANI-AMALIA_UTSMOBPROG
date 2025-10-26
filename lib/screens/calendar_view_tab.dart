// file: lib/screens/calendar_view_tab.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';

class CalendarViewTab extends StatelessWidget {
  final List<JournalEntry> entries;

  const CalendarViewTab({Key? key, required this.entries}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Kelompokkan entri berdasarkan Bulan dan Tahun
    final Map<String, List<JournalEntry>> entriesByMonth = {};
    for (var entry in entries) {
      final monthYear = DateFormat('MMMM yyyy', 'id_ID').format(entry.date);
      if (!entriesByMonth.containsKey(monthYear)) {
        entriesByMonth[monthYear] = [];
      }
      entriesByMonth[monthYear]!.add(entry);
    }

    if (entriesByMonth.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.calendarDays, size: 64, color: Colors.white70),
            SizedBox(height: 16),
            Text(
              "Belum ada catatan.",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      );
    }

    // 2. Tampilkan daftar bulan
    return ListView.builder(
      padding: const EdgeInsets.all(16).copyWith(bottom: 100),
      itemCount: entriesByMonth.keys.length,
      itemBuilder: (context, index) {
        final month = entriesByMonth.keys.elementAt(index);
        final monthEntries = entriesByMonth[month]!;

        // 3. Tampilkan kartu untuk setiap bulan
        return _buildMonthCard(context, month, monthEntries);
      },
    );
  }

  Widget _buildMonthCard(
    BuildContext context,
    String month,
    List<JournalEntry> monthEntries,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  month,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ),
              // 4. Tampilkan daftar entri di dalam bulan tsb
              ...monthEntries.map((entry) => _buildEntryTile(context, entry)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // 5. Tampilan ringkas untuk setiap entri
  Widget _buildEntryTile(BuildContext context, JournalEntry entry) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          // Tampilan Tanggal
          Container(
            width: 60,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.purple, Colors.pink],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('d').format(entry.date), // Tanggal (angka)
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  DateFormat('E', 'id_ID').format(entry.date), // Hari (Singkat)
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Judul dan Konten
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  entry.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black.withOpacity(0.6),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
