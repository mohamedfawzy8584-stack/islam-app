import 'package:flutter/material.dart';

import '../data/adhkar.dart';
import '../services/settings.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, this.initialCategory = 'morning'});
  final String initialCategory;

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final Map<String, int> _remaining = {};

  @override
  void initState() {
    super.initState();
    final idx = kDhikrCategories.indexOf(widget.initialCategory);
    _tab = TabController(
        length: kDhikrCategories.length,
        vsync: this,
        initialIndex: idx < 0 ? 0 : idx);
    for (final d in kAdhkar) {
      _remaining[d.id] = d.count;
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأذكار'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppSkin.muted(context),
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          dividerColor: Colors.transparent,
          labelStyle:
              const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
          tabs: kDhikrCategories
              .map((c) => Tab(text: kDhikrCategoryNames[c]))
              .toList(),
          onTap: (_) => setState(() {}),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: kDhikrCategories.map((cat) {
          final items = kAdhkar.where((d) => d.category == cat).toList();
          final done =
              items.where((d) => (_remaining[d.id] ?? d.count) <= 0).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            children: [
              AppCard(
                child: Row(
                  children: [
                    ProgressRing(
                      value: items.isEmpty ? 0 : done / items.length,
                      size: 58,
                      child: Text(
                        '${arabicDigits('${items.isEmpty ? 0 : ((done / items.length) * 100).round()}')}%',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('تقدم ${kDhikrCategoryNames[cat]}',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${arabicDigits('$done')} من ${arabicDigits('${items.length}')} أذكار مكتملة',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final d in items)
                _DhikrCard(
                  dhikr: d,
                  remaining: _remaining[d.id] ?? d.count,
                  onTap: () => setState(() {
                    final r = _remaining[d.id] ?? d.count;
                    if (r > 0) _remaining[d.id] = r - 1;
                  }),
                  onReset: () => setState(() => _remaining[d.id] = d.count),
                ),
              const SizedBox(height: 8),
              Text(
                'المصدر: حصن المسلم من أذكار الكتاب والسنة — سعيد بن علي بن وهف القحطاني.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.dhikr,
    required this.remaining,
    required this.onTap,
    required this.onReset,
  });
  final Dhikr dhikr;
  final int remaining;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesStore.instance;
    final isFav = favs.dhikrFavorites.contains(dhikr.id);
    final done = remaining <= 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dhikr.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: 8),
                ChipPill(
                  text: '× ${arabicDigits('${dhikr.count}')}',
                  color: AppColors.primary,
                  background: AppColors.accentSoft.withValues(alpha: 0.5),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? AppColors.accent : AppSkin.muted(context),
                    size: 20,
                  ),
                  tooltip: 'مفضلة',
                  onPressed: () async {
                    await favs.toggleDhikr(dhikr.id);
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              dhikr.text,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18 * AppSettings.instance.fontScale,
                height: 1.95,
              ),
            ),
            if (dhikr.note != null) ...[
              const SizedBox(height: 4),
              Text(dhikr.note!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                CounterButton(
                    remaining: remaining, total: dhikr.count, onTap: onTap),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    done
                        ? 'أحسنت، أكملت هذا الذكر'
                        : 'اضغط الدائرة عند كل تكرار — المتبقي ${arabicDigits('$remaining')}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(onPressed: onReset, child: const Text('إعادة')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
