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
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث في الأحاديث...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: topics
                  .map((t) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(t),
                          selected: _topic == t,
                          showCheckmark: false,
                          labelStyle: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _topic == t
                                ? Colors.white
                                : AppSkin.text(context),
                          ),
                          onSelected: (_) => setState(() => _topic = t),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا توجد نتائج',
                    subtitle: 'جرّب كلمة أخرى أو موضوعاً آخر',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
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
                                  ChipPill(
                                    text: h.topic,
                                    color: AppColors.primary,
                                    background: AppColors.accentSoft
                                        .withValues(alpha: 0.5),
                                  ),
                                  const SizedBox(width: 6),
                                  ChipPill(
                                    text: h.grade,
                                    color: AppColors.success,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: isFav
                                          ? AppColors.accent
                                          : AppSkin.muted(context),
                                      size: 20,
                                    ),
                                    tooltip: 'مفضلة',
                                    onPressed: () async {
                                      await favs.toggleHadith(h.id);
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h.text,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 18 * AppSettings.instance.fontScale,
                                  height: 1.95,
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
