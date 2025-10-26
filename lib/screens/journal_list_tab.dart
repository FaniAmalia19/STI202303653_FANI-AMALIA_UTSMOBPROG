// file: lib/screens/journal_list_tab.dart

import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/widgets/journal_card.dart';

class JournalListTab extends StatelessWidget {
  final List<JournalEntry> entries;
  final Function(JournalEntry) onEdit;
  final Function(String) onDelete;

  const JournalListTab({
    Key? key,
    required this.entries,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      // Tampilan jika data kosong
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.bookOpen,
                size: 64, color: Color.fromARGB(148, 255, 255, 255)),
            SizedBox(height: 16),
            Text(
              "Belum ada catatan journal.",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
            Text(
              "Tekan tombol '+' untuk memulai",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    // --- Wajib UTS: ListView.builder ---
    return ListView.builder(
      padding: const EdgeInsets.all(
        16,
      ).copyWith(bottom: 100), // Padding untuk FAB
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: JournalCard(
            entry: entry,
            onEdit: () => onEdit(entry),
            onDelete: () => onDelete(entry.id),
          ),
        );
      },
    );
  }
}
