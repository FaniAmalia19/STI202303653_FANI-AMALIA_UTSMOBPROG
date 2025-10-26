// file: lib/screens/settings_tab.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:personal_journal/models/journal_entry.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({Key? key, required List<JournalEntry> entries})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 100),
      children: [
        const SizedBox(height: 24),
        // Kartu Tentang
        _buildSettingCard(
          context: context, // <-- pass as named parameter
          icon: LucideIcons.info,
          title: 'Tentang Aplikasi',
          subtitle: 'Versi dan informasi',
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'Personal Journal',
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(LucideIcons.bookHeart,
                  size: 48, color: Colors.purple),
              children: [
                const Text(
                    'Aplikasi ini dibuat untuk memenuhi tugas UTS Mata Kuliah Mobile Programing STMIK WIDYA UTAMA.'),
              ],
            );
          },
        ),
        // Tambahkan kartu pengaturan lain di sini jika perlu
      ],
    );
  }

  Widget _buildSettingCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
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
          child: ListTile(
            onTap: onTap,
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.pink],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            title: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(color: Colors.black.withOpacity(0.7)),
            ),
            trailing: const Icon(LucideIcons.chevronRight, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
