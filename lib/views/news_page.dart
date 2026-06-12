import 'package:flutter/material.dart';
import 'package:flutter_project_scoregg/translation_helper.dart'; // Memastikan helper translasi di-import

import '../main.dart'; // Memastikan languageNotifier di-import dari main.dart
import 'news_detail_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  int _selectedTab = 0; // 0: Terbaru, 1: Berita Lama / Arsip

  // Database dummy berita terbaru yang mendukung multi-bahasa
  final List<Map<String, dynamic>> _latestNews = [
    {
      "id": "1",
      "category": "MPL ID S17",
      "date": "June 5 2026",
      "readTime": "3 Min Read",
      "image":
          "https://images.unsplash.com/photo-1542751371-adc38448a05e?q=80&w=600&auto=format&fit=crop",
      "title": {
        "id": "Playoff MPL ID Season 17: RRQ Hoshi Dominasi Hari Pertama",
        "en": "MPL ID Season 17 Playoffs: RRQ Hoshi Dominates Day One",
        "ja": "MPL ID シーズン17 プレイオフ：RRQ Hoshiが初日を圧倒",
      },
      "summary": {
        "id":
            "RRQ Hoshi tampil garang dengan mengalahkan Team Liquid ID 3-0 tanpa balas di hari pertama Playoff...",
        "en":
            "RRQ Hoshi put on a fierce performance by sweeping Team Liquid ID 3-0 on the first day of the Playoffs...",
        "ja": "RRQ Hoshiはプレイオフ初日にTeam Liquid IDを3-0で破り、圧倒的なパフォーマンスを披露...",
      },
      "content": {
        "id":
            "Babak playoff MPL Indonesia Season 17 akhirnya resmi dimulai di Jakarta. Pertandingan pembuka mempertemukan sang raja RRQ Hoshi dengan rival tangguh mereka, Team Liquid ID. RRQ Hoshi tampil sangat dominan sejak game pertama dan memenangkan seri BO5 ini dengan skor mutlak 3-0.\n\nSutsujin yang bermain sebagai Jungler berhasil mengendalikan tempo permainan dengan baik, didukung oleh inisiasi brilian dari Idok. Dengan hasil ini, RRQ Hoshi berhak maju ke babak berikutnya di upper bracket, sementara Team Liquid ID harus turun ke lower bracket.",
        "en":
            "The MPL Indonesia Season 17 playoffs have officially begun in Jakarta. The opening match brought together the kings, RRQ Hoshi, against their tough rivals, Team Liquid ID. RRQ Hoshi looked highly dominant since the first game and swept this BO5 series with an absolute score of 3-0.\n\nSutsujin, playing as Jungler, successfully controlled the game's tempo, backed by brilliant initiations from Idok. With this result, RRQ Hoshi advances to the next round in the upper bracket, while Team Liquid ID drops to the lower bracket.",
        "ja":
            "MPL インドネシア シーズン17のプレイオフがジャカルタで正式に開幕しました。開幕戦では、王座RRQ Hoshiと強敵Team Liquid IDが激突。RRQ Hoshiは第1ゲームから圧倒的な強さを見せ、このBO5シリーズを3-0のストレートで制しました。\n\nジャングラーとしてプレイしたSutsujinがゲームのテンポをうまくコントロールし、Idokの見事な仕掛けがそれを支えました。この結果、RRQ Hoshiはアッパーブラケットの次ラウンドに進出し、Team Liquid IDはロワーブラケットに回ることになります。",
      },
    },
    {
      "id": "2",
      "category": "EWC 2026",
      "date": "June 4 2026",
      "readTime": "4 Min Read",
      "image":
          "https://images.unsplash.com/photo-1511512578047-dfb367046420?q=80&w=600&auto=format&fit=crop",
      "title": {
        "id":
            "Esports World Cup 2026 Siap Digelar di Paris Mulai Juli Hingga Agustus",
        "en":
            "Esports World Cup 2026 Ready to be Held in Paris from July to August",
        "ja": "eスポーツワールドカップ2026が7月から8月にかけてパリで開催決定",
      },
      "summary": {
        "id":
            "Turnamen terbesar Esports World Cup (EWC) 2026 resmi diumumkan bakal berlangsung di Paris pada Juli-Agustus 2026 dengan sistem kualifikasi ketat...",
        "en":
            "The biggest tournament, Esports World Cup (EWC) 2026, has been officially announced to take place in Paris during July-August 2026 with a strict qualification system...",
        "ja":
            "最大のトーナメントであるeスポーツワールドカップ（EWC）2026が、厳格な予選システムのもと、2026年7〜8月にパリで開催されることが正式発表されました...",
      },
      "content": {
        "id":
            "Ajang kompetisi olahraga elektronik terbesar di dunia, Esports World Cup (EWC) 2026, telah resmi diumumkan akan diselenggarakan di Paris, Prancis. Kompetisi akbar ini dijadwalkan berlangsung sepanjang bulan Juli hingga Agustus 2026 mendatang.\n\nUntuk mendapatkan tiket masuk ke panggung utama EWC 2026 di Paris, seluruh tim dari berbagai penjuru dunia harus melewati babak kualifikasi regional yang sangat kompetitif. Beberapa cabang game populer seperti Mobile Legends, Valorant, Dota 2, dan PUBG Mobile akan segera menyelenggarakan kualifikasi terbuka bagi tim amatir maupun profesional yang ingin memperebutkan slot tiket bertanding di Paris.",
        "en":
            "The world's largest electronic sports competition, the Esports World Cup (EWC) 2026, has been officially announced to be held in Paris, France. This grand competition is scheduled to run throughout July to August 2026.\n\nTo secure a ticket to the main stage of EWC 2026 in Paris, teams from all over the world must clear highly competitive regional qualifiers. Several popular game titles such as Mobile Legends, Valorant, Dota 2, and PUBG Mobile will soon host open qualifiers for both amateur and professional teams fighting for a ticket slot to Paris.",
        "ja":
            "世界最大の電子スポーツ大会「eスポーツワールドカップ（EWC）2026」が、フランス・パリで開催されることが正式に発表されました。この最高峰の大会は2026年7月から8月にかけて開催される予定です。\n\nパリのEWC 2026メインステージへの切符を手にするため、世界中のチームが非常に競争の激しい地域予選を勝ち抜く必要があります。Mobile Legends、Valorant、Dota 2、PUBG Mobileといった人気ゲームタイトルが、パリ行きのスロットをかけてアマチュア・プロ問わず参加できるオープン予選を間もなく開催します。",
      },
    },
    {
      "id": "3",
      "category": "VCT 2026",
      "date": "June 12 2026",
      "readTime": "3 Min Read",
      "image":
          "https://images.unsplash.com/photo-1553481187-be93c21490a9?q=80&w=600&auto=format&fit=crop",
      "title": {
        "id":
            "Playoffs VCT Champions 2026: Sentinels Jumpa Fnatic di Semifinal",
        "en":
            "VCT Champions 2026 Playoffs: Sentinels to Meet Fnatic in Semifinals",
        "ja": "VCT チャンピオンズ 2026 プレイオフ：セミファイナルでSentinelsとFnaticが激突",
      },
      "summary": {
        "id":
            "Pertandingan el clasico Valorant dunia akan segera tersaji setelah kedua tim mengamankan tiket semifinal upper bracket...",
        "en":
            "A global Valorant el clasico match is just around the corner as both teams secured their upper bracket semifinal spots...",
        "ja": "両チームがアッパーブラケットの準決勝進出を決めたことで、世界のValorantの伝統の一戦がまもなく実現します...",
      },
      "content": {
        "id":
            "Babak playoffs VCT Champions 2026 semakin memanas. Dua raksasa Valorant global, Sentinels dari Amerika Utara dan Fnatic dari EMEA, dipastikan akan saling berhadapan di babak semifinal upper bracket setelah mengalahkan lawan-lawannya masing-masing.\n\nSentinels berhasil menaklukkan Paper Rex lewat pertandingan sengit 2-1, sementara Fnatic tampil dominan menggilas perwakilan Korea, Gen.G, dengan skor 2-0. Pertandingan semifinal ini diprediksi akan berjalan sangat ketat mengingat ambisi besar kedua tim untuk menembus babak Grand Final.",
        "en":
            "The VCT Champions 2026 playoffs are heating up. Two global Valorant giants, Sentinels from North America and Fnatic from EMEA, are confirmed to face each other in the upper bracket semifinals after defeating their respective opponents.\n\nSentinels successfully conquered Paper Rex in a tight 2-1 match, while Fnatic looked dominant sweeping South Korean representative Gen.G 2-0. This semifinal match is predicted to be extremely close given the massive ambition of both teams to reach the Grand Final.",
        "ja":
            "VCT チャンピオンズ 2026のプレイオフが白熱しています。北米のSentinelsとEMEAのFnaticという世界のValorant2大巨頭が、それぞれの対戦相手を破り、アッパーブラケット準決勝で対戦することが決定しました。\n\nSentinelsは激戦の末にPaper Rexを2-1で下し、Fnaticは韓国代表のGen.Gを2-0で圧倒しました。グランドファイナル進出という両チームの大きな野心を考えると、この準決勝は非常にタイトな戦いになると予想されます。",
      },
    },
  ];

  // Database dummy berita lama yang mendukung multi-bahasa
  final List<Map<String, dynamic>> _oldNews = [
    {
      "id": "4",
      "category": "M-Series History",
      "date": "17 Desember 2023",
      "readTime": "5 Min Read",
      "image":
          "https://images.unsplash.com/photo-1560253023-3ec5d502959f?q=80&w=600&auto=format&fit=crop",
      "title": {
        "id": "Kilas Balik M5 World Championship: Kebangkitan AP.Bren Filipina",
        "en":
            "M5 World Championship Flashback: The Rise of Philippines' AP.Bren",
        "ja": "M5世界選手権の回想：フィリピンAP.Brenの台頭",
      },
      "summary": {
        "id":
            "Mengenang kembali dominasi AP.Bren di kandang sendiri saat menjuarai turnamen kasta tertinggi MLBB dunia M5...",
        "en":
            "Recalling the dominance of AP.Bren on their home turf when they won M5, the highest tier tournament in world MLBB...",
        "ja": "世界MLBBの最高峰大会「M5」を制し、ホームの地で圧倒的な強さを見せたAP.Brenの雄姿を振り返る...",
      },
      "content": {
        "id":
            "M5 World Championship yang digelar di Manila, Filipina menjadi panggung pembuktian bagi tim tuan rumah AP.Bren. Tampil konsisten sejak babak grup, AP.Bren berhasil menembus grand final dan mengalahkan tim kuat Indonesia, ONIC Esports, dalam laga sengit Best of 7 yang berakhir dengan skor 4-3.\n\nKemenangan ini mencatatkan AP.Bren sebagai tim pertama yang berhasil merengkuh gelar juara dunia M-Series sebanyak dua kali, sekaligus membuktikan dominasi Filipina dalam skena kompetitif Mobile Legends global pada saat itu.",
        "en":
            "The M5 World Championship held in Manila, Philippines became the ultimate proving ground for the host team, AP.Bren. Performing consistently since the group stage, AP.Bren successfully reached the grand final and defeated Indonesia's powerhouse, ONIC Esports, in a fierce Best of 7 match that ended 4-3.\n\nThis victory marked AP.Bren as the first team to ever capture the M-Series world championship title twice, solidifying the Philippines' dominance in the global Mobile Legends competitive scene at that time.",
        "ja":
            "フィリピンのマニラで開催されたM5世界選手権は、ホストチームであるAP.Brenの証明の舞台となりました。グループステージから安定したパフォーマンスを見せたAP.Brenはグランドファイナルに進出し、インドネシアの強豪ONIC Esportsを4-3 di 激戦（Best of 7）の末に破りました。\n\nこの勝利により、AP.BrenはMシリーズの世界王座を2度獲得した史上初のチームとなり、当時の世界のMobile Legends競技シーンにおけるフィリピンの圧倒的な実力を証明しました。",
      },
    },
    {
      "id": "5",
      "category": "PMGC 2025",
      "date": "14 Januari 2025",
      "readTime": "4 Min Read",
      "image":
          "https://images.unsplash.com/photo-1538481199705-c710c4e965fc?q=80&w=600&auto=format&fit=crop",
      "title": {
        "id": "Evaluasi Hasil PMGC 2025: Pembelajaran Berharga Tim Indonesia",
        "en": "PMGC 2025 Evaluation: Valuable Lessons for Indonesian Teams",
        "ja": "PMGC 2025の評価：インドネシアチームにとっての貴重な教訓",
      },
      "summary": {
        "id":
            "Tim perwakilan Indonesia harus puas di posisi papan tengah, evaluasi besar-besaran disiapkan untuk musim depan...",
        "en":
            "The Indonesian representative teams had to settle for a mid-table finish, massive evaluations are prepared for next season...",
        "ja": "インドネシア代表チームは中位に甘んじる結果となり、来シーズンに向けて大規模な見直しが予定されています...",
      },
      "content": {
        "id":
            "Turnamen PUBG Mobile Global Championship (PMGC) 2025 berakhir dengan tim perwakilan Indonesia harus puas berada di papan tengah klasemen akhir. Meskipun sempat tampil menjanjikan di babak liga, konsistensi di babak grand final masih menjadi pekerjaan rumah yang besar.\n\nPihak manajemen tim menyatakan akan segera melakukan evaluasi besar-besaran, termasuk perbaikan taktik rotasi dan penyesuaian susunan pemain, guna bersiap menghadapi turnamen-turnamen internasional di musim kompetisi berikutnya.",
        "en":
            "The PUBG Mobile Global Championship (PMGC) 2025 tournament concluded with the Indonesian representative teams settling in the middle of the final standings. Despite showing promise during the league stage, consistency in the grand finals remains a massive homework item.\n\nThe team management stated they will immediately conduct a major evaluation, including improvements in rotation tactics and roster adjustments, to prepare for international tournaments in the upcoming competitive season.",
        "ja":
            "PUBG Mobile Global Championship (PMGC) 2025は、インドネシア代表チームが最終順位の中位に留まる形で幕を閉じました。リーグステージでは有望なパフォーマンスを見せたものの、グランドファイナルでの安定感が依然として大きな課題となっています。\n\nチーム管理陣は、次の競技シーズンにおける国際大会に備え、ロテーション戦術の改善やロースターの調整を含む大規模な評価・見直しを即座に行うと表明しました。",
      },
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> activeNews = _selectedTab == 0
        ? _latestNews
        : _oldNews;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF050B18) : const Color(0xFFF4F6F9);
    final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1D24);
    final subTextColor = isDark ? Colors.grey : const Color(0xFF6C727F);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardColor,
            title: Text(
              // PERBAIKAN KEY: dari 'Esports News' ke 'esports_news' sesuai translation_helper Anda
              AppTranslations.translate(currentLang, 'esports_news'),
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: IconThemeData(color: textColor),
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Tab Selector (Terbaru vs Lama)
                Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.08),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                  ),
                  child: Row(
                    children: [
                      _buildTabButton(
                        0,
                        currentLang == 'id'
                            ? "Terbaru 📰"
                            : currentLang == 'ja'
                            ? "最新 📰"
                            : "Latest 📰",
                        subTextColor,
                      ),
                      _buildTabButton(
                        1,
                        currentLang == 'id'
                            ? "Arsip 📜"
                            : currentLang == 'ja'
                            ? "アーカイブ 📜"
                            : "Archive 📜",
                        subTextColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // News List
                Expanded(
                  child: ListView.builder(
                    itemCount: activeNews.length,
                    itemBuilder: (context, index) {
                      final news = activeNews[index];

                      String titleText =
                          news['title'][currentLang] ?? news['title']['en'];
                      String summaryText =
                          news['summary'][currentLang] ?? news['summary']['en'];
                      String contentText =
                          news['content'][currentLang] ?? news['content']['en'];

                      // PERBAIKAN TIPE DATA: Gunakan Map<String, dynamic> agar data bertipe non-string (seperti id/image) tidak rusak atau bermasalah di detail page
                      final Map<String, dynamic> localizedNewsItem = {
                        "id": news['id'] ?? "",
                        "category": news['category'] ?? "Esports",
                        "date": news['date'] ?? "",
                        "readTime": news['readTime'] ?? "",
                        "image": news['image'] ?? "",
                        "title": titleText,
                        "summary": summaryText,
                        "content": contentText,
                      };

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewsDetailPage(
                                newsItem: Map<String, String>.from(
                                  localizedNewsItem,
                                ),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(16),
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
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Thumbnail Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  localizedNewsItem['image'].toString(),
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 100,
                                      height: 100,
                                      color: isDark ? Colors.grey[800] : Colors.grey[300],
                                      child: Icon(
                                        Icons.broken_image,
                                        color: subTextColor,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),

                              // News Text
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          localizedNewsItem['category']
                                              .toString(),
                                          style: const TextStyle(
                                            color: Colors.deepOrangeAccent,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          localizedNewsItem['date'].toString(),
                                          style: TextStyle(
                                            color: subTextColor,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      localizedNewsItem['title'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      localizedNewsItem['summary'].toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: subTextColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabButton(int index, String title, Color subTextColor) {
    bool isActive = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.deepOrangeAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            maxLines:
                1, // PERBAIKAN: Cegah text membengkak ke bawah membuat overflow
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isActive ? Colors.white : subTextColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
