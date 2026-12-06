import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/kids.dart';
import '../theme.dart';
import '../widgets/common.dart';

class KidsScreen extends StatefulWidget {
  const KidsScreen({super.key});

  @override
  State<KidsScreen> createState() => _KidsScreenState();
}

class _KidsScreenState extends State<KidsScreen> {
  final Set<String> _read = {};
  int _quizScore = -1;
  int _quizAnswered = 0;
  int _currentQ = 0;
  int? _picked;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _read.addAll(prefs.getStringList('kidsRead') ?? const []);
      _quizScore = prefs.getInt('kidsQuizBest') ?? -1;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('kidsRead', _read.toList());
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        kKidLessons.isEmpty ? 0.0 : _read.length / kKidLessons.length;
    return Scaffold(
      appBar: AppBar(title: const Text('ركن الأطفال')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('تعلّم بأسلوب ممتع',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text(
                  'قصص ودروس قصيرة مراجعة لغوياً وتربوياً، مع اختبار بسيط في النهاية.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.border,
                  color: AppColors.success,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 4),
                Text(
                  'قرأت ${arabicDigits('${_read.length}')} من ${arabicDigits('${kKidLessons.length}')} دروس${_quizScore >= 0 ? ' — أفضل نتيجة في الاختبار: ${arabicDigits('$_quizScore')}/${arabicDigits('${kKidQuiz.length}')} ' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'دروس قصيرة'),
          const SizedBox(height: 12),
          for (final lesson in kKidLessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(lesson.title,
                              style: Theme.of(context).textTheme.titleLarge),
                        ),
                        if (_read.contains(lesson.id))
                          const Icon(Icons.check_circle,
                              color: AppColors.success),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(lesson.story,
                        style: const TextStyle(fontSize: 15, height: 1.8)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.ivory,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star,
                              color: AppColors.accent, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(lesson.value,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('المصدر: ${lesson.reference}',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () async {
                          setState(() => _read.add(lesson.id));
                          await _saveProgress();
                        },
                        child: Text(_read.contains(lesson.id)
                            ? 'تمت القراءة ✓'
                            : 'أكملت القراءة'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'اختبر نفسك'),
          const SizedBox(height: 12),
          AppCard(child: _buildQuiz()),
        ],
      ),
    );
  }

  Widget _buildQuiz() {
    if (_quizAnswered >= kKidQuiz.length) {
      return Column(
        children: [
          Text(
            'نتيجتك: ${arabicDigits('$_quizScore')} من ${arabicDigits('${kKidQuiz.length}')}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            _quizScore == kKidQuiz.length
                ? 'ممتاز! أنت بطل'
                : _quizScore >= 3
                    ? 'أحسنت! راجع الدروس وحاول مرة أخرى لتحصل على العلامة الكاملة'
                    : 'لا بأس، اقرأ الدروس مرة أخرى وحاول من جديد',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => setState(() {
              _quizAnswered = 0;
              _currentQ = 0;
              _picked = null;
            }),
            child: const Text('إعادة الاختبار'),
          ),
        ],
      );
    }
    final q = kKidQuiz[_currentQ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'السؤال ${arabicDigits('${_currentQ + 1}')} من ${arabicDigits('${kKidQuiz.length}')}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        Text(q.question,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: _picked == null
                      ? null
                      : i == q.correctIndex
                          ? AppColors.success.withValues(alpha: 0.15)
                          : i == _picked
                              ? Colors.red.withValues(alpha: 0.12)
                              : null,
                ),
                onPressed: _picked == null
                    ? () => setState(() {
                          _picked = i;
                          _quizAnswered++;
                          if (_quizScore < 0) _quizScore = 0;
                          if (i == q.correctIndex) _quizScore++;
                        })
                    : null,
                child: Text(q.options[i]),
              ),
            ),
          ),
        if (_picked != null) ...[
          Text(
            _picked == q.correctIndex ? 'إجابة صحيحة، أحسنت!' : 'إجابة غير صحيحة، الإجابة الصحيحة: ${q.options[q.correctIndex]}',
            style: TextStyle(
                color: _picked == q.correctIndex
                    ? AppColors.success
                    : Colors.red,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              onPressed: () async {
                setState(() {
                  _currentQ++;
                  _picked = null;
                });
                final prefs = await SharedPreferences.getInstance();
                if (_quizAnswered >= kKidQuiz.length) {
                  final best = prefs.getInt('kidsQuizBest') ?? -1;
                  if (_quizScore > best) {
                    await prefs.setInt('kidsQuizBest', _quizScore);
                  }
                }
              },
              child: Text(_currentQ + 1 >= kKidQuiz.length
                  ? 'عرض النتيجة'
                  : 'السؤال التالي'),
            ),
          ),
        ],
      ],
    );
  }
}
