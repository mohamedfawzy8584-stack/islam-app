import 'package:flutter/material.dart';

import '../data/hadith.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  String _query = '';
  String _topic = 'الكل';

  @override
  Widget build(BuildContext context) {
    final topics = ['الكل', ...{for (final h in kHadiths) h.topic}];
    final filtered = kHadiths.where((h) {
      final okTopic = _topic == 'الكل' || h.topic == _topic;
      final okQuery = _query.isEmpty ||
          h.text.contains(_query) ||
          h.topic.contains(_query) ||
          h.source.contains(_query);
      return okTopic && okQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الحديث الشريف')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث في الأحاديث...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.border),
                ),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: topics
                  .map((t) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(t),
                          selected: _topic == t,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: _topic == t ? Colors.white : AppColors.text,
                            fontFamily: 'Cairo',
                          ),
                          onSelected: (_) => setState(() => _topic = t),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off,
                    title: 'لا توجد نتائج',
                    subtitle: 'جرّب كلمة أخرى أو موضوعاً آخر',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final h = filtered[i];
                      final favs = FavoritesStore.instance;
                      final isFav = favs.hadithFavorites.contains(h.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(h.topic,
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 12)),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(h.grade,
                                        style: const TextStyle(
                                            color: AppColors.success,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700)),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFav
                                            ? Colors.red
                                            : AppColors.muted),
                                    tooltip: 'مفضلة',
                                    onPressed: () async {
                                      await favs.toggleHadith(h.id);
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                h.text,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 19 * AppSettings.instance.fontScale,
                                  height: 1.9,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${h.source} — ${h.reference}',
                                style: Theme.of(context).textTheme.bodySmall,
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
    );
  }
}
