import 'package:flutter/material.dart';

import '../data/adhkar.dart';
import '../data/hadith.dart';
import '../data/surahs.dart';
import '../services/quran_repository.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'quran_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final favs = FavoritesStore.instance;
    final dhikrs =
        kAdhkar.where((d) => favs.dhikrFavorites.contains(d.id)).toList();
    final hadiths =
        kHadiths.where((h) => favs.hadithFavorites.contains(h.id)).toList();
    final bookmarks = favs.ayahBookmarks.toList()..sort();
    final isEmpty =
        bookmarks.isEmpty && dhikrs.isEmpty && hadiths.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border,
              title: 'لا توجد عناصر محفوظة بعد',
              subtitle: 'اضغط على رقم الآية في شاشة القراءة، أو على القلب في الأذكار والأحاديث لحفظها هنا',
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (bookmarks.isNotEmpty) ...[
                  const SectionHeader(title: 'آيات مرجعية'),
                  const SizedBox(height: 12),
                  for (final key in bookmarks)
                    _BookmarkTile(
                      keyString: key,
                      onDeleted: () async {
                        await favs.removeAyah(key);
                        if (mounted) setState(() {});
                      },
                    ),
                  const SizedBox(height: 16),
                ],
                if (dhikrs.isNotEmpty) ...[
                  const SectionHeader(title: 'أذكار مفضلة'),
                  const SizedBox(height: 12),
                  for (final d in dhikrs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(kDhikrCategoryNames[d.category] ?? '',
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(d.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontFamily: 'Amiri', fontSize: 17, height: 1.8)),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () async {
                                  await favs.toggleDhikr(d.id);
                                  if (mounted) setState(() {});
                                },
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('حذف'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
                if (hadiths.isNotEmpty) ...[
                  const SectionHeader(title: 'أحاديث مفضلة'),
                  const SizedBox(height: 12),
                  for (final h in hadiths)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.topic,
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(h.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontFamily: 'Amiri', fontSize: 17, height: 1.8)),
                            Text('${h.source} — ${h.reference}',
                                style: Theme.of(context).textTheme.bodySmall),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () async {
                                  await favs.toggleHadith(h.id);
                                  if (mounted) setState(() {});
                                },
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('حذف'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  const _BookmarkTile({required this.keyString, required this.onDeleted});
  final String keyString;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final parts = keyString.split(':');
    final surahNo = int.tryParse(parts[0]) ?? 1;
    final ayahNo = int.tryParse(parts[1]) ?? 1;
    final surah = kSurahs[surahNo - 1];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () async {
          final ayahs =
              await QuranRepository.instance.ayahsOf(surahNo);
          if (!context.mounted) return;
          final text = ayahNo <= ayahs.length ? ayahs[ayahNo - 1] : '';
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('سورة ${surah.name} — آية ${arabicDigits('$ayahNo')}'),
              content: Text(text,
                  style: const TextStyle(
                      fontFamily: 'Amiri', fontSize: 20, height: 2.0)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('إغلاق')),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => QuranReaderScreen(surah: surah)));
                  },
                  child: const Text('فتح السورة'),
                ),
              ],
            ),
          );
        },
        child: Row(
          children: [
            const Icon(Icons.bookmark, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'سورة ${surah.name} — الآية ${arabicDigits('$ayahNo')}',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.muted),
              tooltip: 'حذف',
              onPressed: onDeleted,
            ),
          ],
        ),
      ),
    );
  }
}
