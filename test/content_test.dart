import 'package:flutter_test/flutter_test.dart';
import 'package:islam/data/adhkar.dart';
import 'package:islam/data/hadith.dart';
import 'package:islam/data/kids.dart';
import 'package:islam/data/surahs.dart';

void main() {
  group('بيانات القرآن', () {
    test('114 سورة و6236 آية', () {
      expect(kSurahs.length, 114);
      expect(
          kSurahs.fold<int>(0, (sum, s) => sum + s.ayahCount), 6236);
      expect(kSurahs.first.name, 'الفاتحة');
      expect(kSurahs.first.ayahCount, 7);
      expect(kSurahs[1].ayahCount, 286);
      expect(kSurahs.last.name, 'الناس');
      expect(kSurahs.last.ayahCount, 6);
    });
  });

  group('الأذكار', () {
    test('كل ذكر له نص ومصدر وعدد أكبر من صفر', () {
      expect(kAdhkar.isNotEmpty, isTrue);
      for (final d in kAdhkar) {
        expect(d.text.trim(), isNotEmpty, reason: d.id);
        expect(d.source.trim(), isNotEmpty, reason: d.id);
        expect(d.count, greaterThan(0), reason: d.id);
        expect(kDhikrCategories, contains(d.category));
      }
    });
    test('التصنيفات الأربعة موجودة', () {
      for (final c in ['morning', 'evening', 'sleep', 'afterPrayer']) {
        expect(kAdhkar.any((d) => d.category == c), isTrue, reason: c);
      }
    });
  });

  group('الأحاديث', () {
    test('كل حديث له نص ومصدر ورقم ودرجة', () {
      expect(kHadiths.length, greaterThanOrEqualTo(5));
      for (final h in kHadiths) {
        expect(h.text.trim(), isNotEmpty, reason: h.id);
        expect(h.source.trim(), isNotEmpty, reason: h.id);
        expect(h.reference.trim(), isNotEmpty, reason: h.id);
        expect(h.grade.trim(), isNotEmpty, reason: h.id);
      }
    });
  });

  group('ركن الأطفال', () {
    test('الدروس والاختبار مكتملان بإجابات صحيحة', () {
      expect(kKidLessons.length, greaterThanOrEqualTo(3));
      for (final l in kKidLessons) {
        expect(l.story.trim(), isNotEmpty);
        expect(l.reference.trim(), isNotEmpty);
      }
      expect(kKidQuiz.length, 5);
      for (final q in kKidQuiz) {
        expect(q.options.length, 3);
        expect(q.correctIndex, inInclusiveRange(0, 2));
      }
    });
  });
}
