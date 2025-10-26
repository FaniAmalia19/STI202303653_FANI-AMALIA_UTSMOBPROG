// file: lib/screens/gallery_tab.dart

import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';

class GalleryTab extends StatelessWidget {
  final List<JournalEntry> entries;

  const GalleryTab({Key? key, required this.entries}) : super(key: key);

  void _showImageDialog(BuildContext context, JournalEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.black.withOpacity(0.8),
          body: Stack(
            children: [
              // Efek blur background
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.black.withOpacity(0.1)),
              ),
              // Konten
              SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: InteractiveViewer(
                        // Bisa di-zoom
                        child: Image.file(
                          File(entry.imagePath!),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat(
                              'EEEE, d MMMM yyyy',
                              'id_ID',
                            ).format(entry.date),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Close
              Positioned(
                top: 50,
                right: 20,
                child: IconButton(
                  icon: const Icon(LucideIcons.x, color: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entriesWithImages =
        entries.where((e) => e.imagePath != null).toList();

    if (entriesWithImages.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.imageOff, size: 64, color: Colors.white70),
            SizedBox(height: 16),
            Text(
              "Belum ada gambar.",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
      );
    }

    // Tampilan Grid
    return GridView.builder(
      padding: const EdgeInsets.all(16).copyWith(bottom: 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 kolom
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0, // Kotak (1:1)
      ),
      itemCount: entriesWithImages.length,
      itemBuilder: (context, index) {
        final entry = entriesWithImages[index];
        return GestureDetector(
          onTap: () => _showImageDialog(context, entry),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.file(File(entry.imagePath!), fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
