// الأذكار: نصوص من «حصن المسلم» للقحطاني — أشهر الأذكار المتفق على نصها.
// كل ذكر يحمل مصدره وعدد مرات تكراره كما في حصن المسلم.
class Dhikr {
  const Dhikr({
    required this.id,
    required this.category,
    required this.text,
    required this.source,
    required this.count,
    this.note,
  });
  final String id;
  final String category; // morning | evening | sleep | afterPrayer
  final String text;
  final String source;
  final int count;
  final String? note;
}

const List<String> kDhikrCategories = ['morning', 'evening', 'sleep', 'afterPrayer'];

const Map<String, String> kDhikrCategoryNames = {
  'morning': 'أذكار الصباح',
  'evening': 'أذكار المساء',
  'sleep': 'أذكار النوم',
  'afterPrayer': 'أذكار بعد الصلاة',
};

const String kAyatAlKursi =
    'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ';

const String kIkhlas =
    'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ';
const String kFalaq =
    'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ';
const String kNas =
    'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ';

const String kSayyidAlIstighfar =
    'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك عليَّ، وأبوء بذنبي، فاغفر لي، فإنه لا يغفر الذنوب إلا أنت';

const List<Dhikr> kAdhkar = [
  // أذكار الصباح
  Dhikr(id: 'm-kursi', category: 'morning', text: kAyatAlKursi, source: 'حصن المسلم — آية الكرسي (البقرة: 255)', count: 1),
  Dhikr(id: 'm-ikhlas', category: 'morning', text: kIkhlas, source: 'حصن المسلم — سورة الإخلاص', count: 3),
  Dhikr(id: 'm-falaq', category: 'morning', text: kFalaq, source: 'حصن المسلم — سورة الفلق', count: 3),
  Dhikr(id: 'm-nas', category: 'morning', text: kNas, source: 'حصن المسلم — سورة الناس', count: 3),
  Dhikr(
    id: 'm-asbahna',
    category: 'morning',
    text: 'أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، ربِّ أسألك خير ما في هذا اليوم وخير ما بعده، وأعوذ بك من شر ما في هذا اليوم وشر ما بعده، ربِّ أعوذ بك من الكسل وسوء الكبر، ربِّ أعوذ بك من عذاب في النار وعذاب في القبر',
    source: 'حصن المسلم — أذكار الصباح',
    count: 1,
  ),
  Dhikr(
    id: 'm-bika',
    category: 'morning',
    text: 'اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور',
    source: 'حصن المسلم — أذكار الصباح',
    count: 1,
  ),
  Dhikr(id: 'm-sayyid', category: 'morning', text: kSayyidAlIstighfar, source: 'حصن المسلم — سيد الاستغفار', count: 1),
  Dhikr(
    id: 'm-afia',
    category: 'morning',
    text: 'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت',
    source: 'حصن المسلم — أذكار الصباح',
    count: 3,
  ),
  Dhikr(
    id: 'm-bismillah',
    category: 'morning',
    text: 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم',
    source: 'حصن المسلم — أذكار الصباح',
    count: 3,
  ),
  Dhikr(
    id: 'm-raditu',
    category: 'morning',
    text: 'رضيت بالله رباً، وبالإسلام ديناً، وبمحمد صلى الله عليه وسلم نبياً',
    source: 'حصن المسلم — أذكار الصباح',
    count: 3,
  ),
  Dhikr(
    id: 'm-hayy',
    category: 'morning',
    text: 'يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين',
    source: 'حصن المسلم — أذكار الصباح',
    count: 1,
  ),
  Dhikr(id: 'm-tasbih', category: 'morning', text: 'سبحان الله وبحمده', source: 'حصن المسلم — أذكار الصباح', count: 100),
  // أذكار المساء
  Dhikr(id: 'e-kursi', category: 'evening', text: kAyatAlKursi, source: 'حصن المسلم — آية الكرسي (البقرة: 255)', count: 1),
  Dhikr(id: 'e-ikhlas', category: 'evening', text: kIkhlas, source: 'حصن المسلم — سورة الإخلاص', count: 3),
  Dhikr(id: 'e-falaq', category: 'evening', text: kFalaq, source: 'حصن المسلم — سورة الفلق', count: 3),
  Dhikr(id: 'e-nas', category: 'evening', text: kNas, source: 'حصن المسلم — سورة الناس', count: 3),
  Dhikr(
    id: 'e-amsayna',
    category: 'evening',
    text: 'أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، ربِّ أسألك خير ما في هذه الليلة وخير ما بعدها، وأعوذ بك من شر ما في هذه الليلة وشر ما بعدها، ربِّ أعوذ بك من الكسل وسوء الكبر، ربِّ أعوذ بك من عذاب في النار وعذاب في القبر',
    source: 'حصن المسلم — أذكار المساء',
    count: 1,
  ),
  Dhikr(
    id: 'e-bika',
    category: 'evening',
    text: 'اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير',
    source: 'حصن المسلم — أذكار المساء',
    count: 1,
  ),
  Dhikr(id: 'e-sayyid', category: 'evening', text: kSayyidAlIstighfar, source: 'حصن المسلم — سيد الاستغفار', count: 1),
  Dhikr(
    id: 'e-kalimat',
    category: 'evening',
    text: 'أعوذ بكلمات الله التامات من شر ما خلق',
    source: 'حصن المسلم — أذكار المساء',
    count: 3,
  ),
  Dhikr(
    id: 'e-bismillah',
    category: 'evening',
    text: 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم',
    source: 'حصن المسلم — أذكار المساء',
    count: 3,
  ),
  Dhikr(id: 'e-tasbih', category: 'evening', text: 'سبحان الله وبحمده', source: 'حصن المسلم — أذكار المساء', count: 100),
  // أذكار بعد الصلاة
  Dhikr(
    id: 'p-istighfar',
    category: 'afterPrayer',
    text: 'أستغفر الله، أستغفر الله، أستغفر الله، اللهم أنت السلام، ومنك السلام، تباركت يا ذا الجلال والإكرام',
    source: 'حصن المسلم — أذكار بعد الصلاة',
    count: 1,
    note: 'الاستغفار ثلاث مرات',
  ),
  Dhikr(
    id: 'p-la-ilaha',
    category: 'afterPrayer',
    text: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد',
    source: 'حصن المسلم — أذكار بعد الصلاة',
    count: 1,
  ),
  Dhikr(id: 'p-subhan', category: 'afterPrayer', text: 'سبحان الله', source: 'حصن المسلم — أذكار بعد الصلاة', count: 33),
  Dhikr(id: 'p-hamd', category: 'afterPrayer', text: 'الحمد لله', source: 'حصن المسلم — أذكار بعد الصلاة', count: 33),
  Dhikr(id: 'p-akbar', category: 'afterPrayer', text: 'الله أكبر', source: 'حصن المسلم — أذكار بعد الصلاة', count: 33),
  Dhikr(
    id: 'p-kursi',
    category: 'afterPrayer',
    text: kAyatAlKursi,
    source: 'حصن المسلم — آية الكرسي بعد الصلاة (البقرة: 255)',
    count: 1,
  ),
  // أذكار النوم
  Dhikr(id: 's-kursi', category: 'sleep', text: kAyatAlKursi, source: 'حصن المسلم — آية الكرسي قبل النوم (البقرة: 255)', count: 1),
  Dhikr(
    id: 's-muawwidhat',
    category: 'sleep',
    text: 'يجمع كفيه ثم ينفث فيهما ويقرأ: سورة الإخلاص، وسورة الفلق، وسورة الناس، ثم يمسح بهما ما استطاع من جسده، يبدأ بهما على رأسه ووجهه وما أقبل من جسده',
    source: 'حصن المسلم — المعوذات قبل النوم',
    count: 3,
  ),
  Dhikr(
    id: 's-bismik',
    category: 'sleep',
    text: 'باسمك ربي وضعت جنبي، وبك أرفعه، فإن أمسكت نفسي فارحمها، وإن أرسلتها فاحفظها بما تحفظ به عبادك الصالحين',
    source: 'حصن المسلم — أذكار النوم',
    count: 1,
  ),
  Dhikr(
    id: 's-qini',
    category: 'sleep',
    text: 'اللهم قني عذابك يوم تبعث عبادك',
    source: 'حصن المسلم — أذكار النوم',
    count: 3,
  ),
  Dhikr(id: 's-amut', category: 'sleep', text: 'باسمك اللهم أموت وأحيا', source: 'حصن المسلم — أذكار النوم', count: 1),
];
