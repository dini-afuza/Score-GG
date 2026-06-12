import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart'; // Sesuaikan path ini jika berbeda

import '../main.dart'; // Sesuaikan path menuju lokasi languageNotifier Anda

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data menggunakan key translasi agar bisa berganti bahasa secara dinamis
    final List<Map<String, String>> notifications = [
      {
        'title_key': 'mpl_live_title',
        'body_key': 'mpl_live_body',
        'time_key': 'just_now', // Menggunakan key untuk waktu lampau
      },
      {
        'title_key': 'vct_update_title',
        'body_key': 'vct_update_body',
        'time_key': '2_hours_ago',
      },
      {
        'title_key': 'premium_activated_title',
        'body_key':
            'premium_welcome', // Menggunakan key karena teks ini ingin di-translate penuh
        'time_key': '1_day_ago',
      },
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050A18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    // Menggunakan ValueListenableBuilder agar halaman langsung merespon saat user mengubah bahasa
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            elevation: 0,
            title: Text(
              // Mengganti teks AppBar secara dinamis
              AppTranslations.translate(currentLang, 'notifications'),
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_off,
                        size: 64,
                        color: Colors.deepOrangeAccent.withValues(alpha: 0.05),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppTranslations.translate(
                          currentLang,
                          'empty_notifications',
                        ),
                        style: TextStyle(color: textColor, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final item = notifications[index];

                    // Logika penentuan teks title
                    final String displayTitle = item.containsKey('title_key')
                        ? AppTranslations.translate(
                            currentLang,
                            item['title_key']!,
                          )
                        : item['title'] ?? '';

                    // Logika penentuan teks body (jika ada body_key gunakan translation, jika tidak gunakan teks bawaan)
                    final String displayBody = item.containsKey('body_key')
                        ? AppTranslations.translate(
                            currentLang,
                            item['body_key']!,
                          )
                        : item['body'] ?? '';

                    // Ambil translasi untuk waktu lampau berdasarkan key
                    final String displayTime = item.containsKey('time_key')
                        ? AppTranslations.translate(
                            currentLang,
                            item['time_key']!,
                          )
                        : '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.08),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: const CircleAvatar(
                          backgroundColor: Colors.deepOrangeAccent,
                          child: Icon(Icons.notifications, color: Colors.white),
                        ),
                        title: Text(
                          displayTitle,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            Text(
                              displayBody,
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey[400]
                                    : const Color(0xFF4B5563),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              displayTime,
                              style: TextStyle(
                                color: isDark
                                    ? Colors.grey[600]
                                    : const Color(0xFF9CA3AF),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
