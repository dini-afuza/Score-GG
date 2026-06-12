import 'package:flutter/material.dart';

class NewsDetailPage extends StatelessWidget {
  final Map<String, String> newsItem;

  const NewsDetailPage({super.key, required this.newsItem});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final dividerColor = isDark ? Colors.white10 : Colors.grey.shade300;
    final contentTextColor = isDark ? Colors.white70 : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // Collapsing App Bar with Image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: bgColor,
            iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    newsItem['image'] ?? 'https://images.unsplash.com/photo-1542751371-adc38448a05e?q=80&w=600&auto=format&fit=crop',
                    fit: BoxFit.cover,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          bgColor,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Article Content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Category Tag and Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepOrangeAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        newsItem['category'] ?? "Esports",
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      newsItem['date'] ?? "",
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // Title
                Text(
                  newsItem['title'] ?? "",
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),

                // Read Time
                Row(
                  children: [
                    Icon(Icons.access_time, color: subTextColor, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      newsItem['readTime'] ?? "3 Min Read",
                      style: TextStyle(color: subTextColor, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: dividerColor),
                const SizedBox(height: 15),

                // Body text
                Text(
                  newsItem['content'] ?? "",
                  style: TextStyle(
                    color: contentTextColor,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
