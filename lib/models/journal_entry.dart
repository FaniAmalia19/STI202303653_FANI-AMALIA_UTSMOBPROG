// file: lib/models/journal_entry.dart

import 'dart:convert'; // Wajib untuk jsonEncode/Decode

class JournalEntry {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String? imagePath; // Kita simpan path file, bukan base64

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.imagePath,
  });

  // --- Wajib untuk Shared Preferences ---

  // Mengubah Map (dari JSON) menjadi objek JournalEntry
  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      date: DateTime.parse(json['date'] as String), // Ubah String ke DateTime
      imagePath: json['imagePath'] as String?,
    );
  }

  // Mengubah objek JournalEntry menjadi Map (untuk JSON)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(), // Ubah DateTime ke String
      'imagePath': imagePath,
    };
  }

  // Helper function untuk encode/decode list
  static String encode(List<JournalEntry> entries) => json.encode(
    entries.map<Map<String, dynamic>>((entry) => entry.toJson()).toList(),
  );

  static List<JournalEntry> decode(String entries) =>
      (json.decode(entries) as List<dynamic>)
          .map<JournalEntry>((item) => JournalEntry.fromJson(item))
          .toList();
}
