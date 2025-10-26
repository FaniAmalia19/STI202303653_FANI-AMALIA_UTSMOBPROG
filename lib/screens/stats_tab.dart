// file: lib/screens/stats_tab.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';

class StatsTab extends StatelessWidget {
  final List<JournalEntry> entries;

  const StatsTab({Key? key, required this.entries}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int totalEntries = entries.length;
    final int entriesWithImages =
        entries.where((e) => e.imagePath != null).length;

    final int thisMonthEntries = entries.where((e) {
      final now = DateTime.now();
      return e.date.year == now.year && e.date.month == now.month;
    }).length;

    return ListView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 100),
      children: [
        const SizedBox(height: 24),

        // Kartu Statistik
        _buildStatCard(
          context: context,
          icon: LucideIcons.fileText,
          label: 'Total Catatan',
          value: totalEntries.toString(),
          color: Colors.purple,
        ),
        _buildStatCard(
          context: context,
          icon: LucideIcons.image,
          label: 'Dengan Gambar',
          value: entriesWithImages.toString(),
          color: Colors.pink,
        ),
        _buildStatCard(
          context: context,
          icon: LucideIcons.trendingUp,
          label: 'Bulan Ini',
          value: thisMonthEntries.toString(),
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: Colors.white.withOpacity(0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
