/// All the words on the app's buttons and screens, in English and Urdu.
///
/// (Letter text is NOT here — it lives in assets/templates/.)
/// To change a word, edit it below. To add a new one, add a line to both
/// maps and a getter at the bottom.
class AppStrings {
  const AppStrings(this.lang);

  final String lang;

  static const _en = {
    'appName': 'Darkhwast',
    'goodMorning': 'Good morning',
    'goodAfternoon': 'Good afternoon',
    'goodEvening': 'Good evening',
    'searchHint': 'Search letters, e.g. leave, CNIC',
    'noResults': 'No letter found. Try another word.',
    'popular': 'Popular letters',
    'letterReady': 'Your letter is ready',
    'pro': 'Darkhwast Pro',
    'proTagline': 'Make your letters look professional',
    'proBenefitSignature': 'Your signature on every letter',
    'proBenefitLetterhead': 'Your own letterhead: name, shop or office',
    'proBenefitNoFooter': 'No "Made with Darkhwast" line on shared letters',
    'proBenefitSupport': 'Support new letters and features',
    'monthly': 'Monthly',
    'yearly': 'Yearly',
    'perMonth': 'per month',
    'perYear': 'per year',
    'subscribe': 'Subscribe',
    'restore': 'Restore purchase',
    'renewNote': 'Renews automatically until you cancel. Cancel anytime in Google Play > Subscriptions.',
    'proUnavailable': 'Pro is not available yet. Please check again later.',
    'plansLoadError': 'Prices could not be loaded. Check your internet and try again.',
    'retry': 'Try again',
    'welcomePro': 'Welcome to Pro!',
    'purchaseFailed': 'Payment did not go through. Please try again.',
    'restored': 'Pro restored',
    'nothingToRestore': 'No Pro subscription found on this Google account',
    'youArePro': 'You have Pro. Thank you!',
    'signatureAndLetterhead': 'Signature & Letterhead',
    'letterhead': 'Letterhead',
    'letterheadHelp': 'Printed at the top of every letter.',
    'letterheadTitle': 'Name, shop or office',
    'letterheadLines': 'Address, phone, email (one per line)',
    'showOnLetters': 'Show on my letters',
    'signature': 'Signature',
    'signatureHelp': 'Placed above your name at the end of the letter.',
    'drawSignature': 'Draw signature',
    'redraw': 'Draw again',
    'delete': 'Delete',
    'signHere': 'Sign here with your finger',
    'clear': 'Clear',
    'save': 'Save',
    'saved': 'Saved',
    'footerNote': 'Shared letters end with "Made with Darkhwast".',
    'remove': 'Remove',
    'proBadge': 'PRO',
    'tagline': 'Write any application in a minute',
    'getStarted': 'Get Started',
    'skip': 'Skip',
    'next': 'Next',
    'startWriting': 'Start Writing',
    'overview1Title': 'Choose your letter',
    'overview1Body': 'Leave, school, complaint, affidavit, bank and police letters, all in one place.',
    'overview2Title': 'Fill a short form',
    'overview2Body': 'Just your name, dates and a few details. Your details are remembered for next time.',
    'overview3Title': 'Share, print or save',
    'overview3Body': 'Get a properly formatted letter in English or Urdu, and send it on WhatsApp.',
    'offline': 'Works offline',
    'help': 'How it works',
    'categories': 'Categories',
    'letterSingular': 'letter',
    'letterPlural': 'letters',
    'soon': 'Coming soon',
    'chooseLetter': 'Choose a letter',
    'chooseLanguage': 'Choose your language',
    'homeQuestion': 'What do you want to write?',
    'language': 'Language',
    'comingSoon': 'More letters will be added here soon.',
    'loadError': 'Letters could not be loaded.',
    'letterLanguage': 'Letter language',
    'urduTypingTip': 'For an Urdu letter, type names and details in Urdu.',
    'makeLetter': 'Make Letter',
    'pleaseFill': 'Please fill this',
    'fixErrors': 'Please fill the boxes marked in red',
    'cnicError': 'Write CNIC like 12345-1234567-1',
    'phoneError': 'Write mobile number like 03001234567',
    'tapToChooseDate': 'Tap to choose a date',
    'optional': 'optional',
    'yourLetter': 'Your Letter',
    'copy': 'Copy',
    'copied': 'Letter copied',
    'whatsapp': 'WhatsApp',
    'noWhatsapp': 'WhatsApp is not installed on this phone',
    'edit': 'Edit',
    // Disclaimer (home screen, About screen, affidavit/police forms).
    'about': 'About',
    'notAffiliated': 'Darkhwast is an independent app and is not affiliated with any government entity.',
    'disclaimerTitle': 'Disclaimer',
    'disclaimerBody':
        'Darkhwast is an independent app made to help people write letters and applications. '
            'It is not affiliated with, endorsed by, or connected to the Government of Pakistan or any government department, office or agency.\n\n'
            'The letters in this app are general templates only. They are not legal advice. '
            'Rules and formats can differ by office, city and province, so always confirm the requirements with the relevant official office before you submit anything.',
    'templateNote': 'This is only a template. Confirm requirements with the relevant official office.',
    'officialLinks': 'Official websites',
    'officialLinksHelp': 'For correct and up-to-date information, visit the official websites:',
    'linkOpenError': 'Could not open the link',
  };

  static const _ur = {
    'appName': 'درخواست',
    'goodMorning': 'صبح بخیر',
    'goodAfternoon': 'السلام علیکم',
    'goodEvening': 'شام بخیر',
    'searchHint': 'خط تلاش کریں، مثلاً چھٹی، شناختی کارڈ',
    'noResults': 'کوئی خط نہیں ملا۔ کوئی اور لفظ آزمائیں۔',
    'popular': 'مقبول خطوط',
    'letterReady': 'آپ کا خط تیار ہے',
    'pro': 'درخواست پرو',
    'proTagline': 'اپنے خطوط کو پروفیشنل بنائیں',
    'proBenefitSignature': 'ہر خط پر آپ کے دستخط',
    'proBenefitLetterhead': 'آپ کا اپنا لیٹر ہیڈ: نام، دکان یا دفتر',
    'proBenefitNoFooter': 'شیئر کیے گئے خطوط پر "درخواست ایپ" کی سطر نہیں',
    'proBenefitSupport': 'نئے خطوط اور فیچرز کی تیاری میں مدد',
    'monthly': 'ماہانہ',
    'yearly': 'سالانہ',
    'perMonth': 'فی ماہ',
    'perYear': 'فی سال',
    'subscribe': 'سبسکرائب کریں',
    'restore': 'خریداری بحال کریں',
    'renewNote': 'منسوخ کرنے تک سبسکرپشن خود بخود تجدید ہوتی رہے گی۔ گوگل پلے میں سبسکرپشنز سے کبھی بھی منسوخ کریں۔',
    'proUnavailable': 'پرو ابھی دستیاب نہیں۔ براہِ کرم بعد میں دوبارہ دیکھیں۔',
    'plansLoadError': 'قیمتیں لوڈ نہیں ہو سکیں۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔',
    'retry': 'دوبارہ کوشش کریں',
    'welcomePro': 'پرو میں خوش آمدید!',
    'purchaseFailed': 'ادائیگی مکمل نہیں ہوئی۔ دوبارہ کوشش کریں۔',
    'restored': 'پرو بحال ہو گیا',
    'nothingToRestore': 'اس گوگل اکاؤنٹ پر کوئی پرو سبسکرپشن نہیں ملی',
    'youArePro': 'آپ کے پاس پرو ہے۔ شکریہ!',
    'signatureAndLetterhead': 'دستخط اور لیٹر ہیڈ',
    'letterhead': 'لیٹر ہیڈ',
    'letterheadHelp': 'ہر خط کے اوپر چھپے گا۔',
    'letterheadTitle': 'نام، دکان یا دفتر',
    'letterheadLines': 'پتہ، فون، ای میل (ہر ایک الگ سطر میں)',
    'showOnLetters': 'میرے خطوط پر دکھائیں',
    'signature': 'دستخط',
    'signatureHelp': 'خط کے آخر میں آپ کے نام کے اوپر لگے گا۔',
    'drawSignature': 'دستخط بنائیں',
    'redraw': 'دوبارہ بنائیں',
    'delete': 'حذف کریں',
    'signHere': 'یہاں انگلی سے دستخط کریں',
    'clear': 'صاف کریں',
    'save': 'محفوظ کریں',
    'saved': 'محفوظ ہو گیا',
    'footerNote': 'شیئر کیے گئے خطوط کے آخر میں "درخواست ایپ" لکھا جاتا ہے۔',
    'remove': 'ہٹائیں',
    'proBadge': 'پرو',
    'tagline': 'ہر قسم کی درخواست، منٹوں میں',
    'getStarted': 'شروع کریں',
    'skip': 'چھوڑیں',
    'next': 'آگے',
    'startWriting': 'لکھنا شروع کریں',
    'overview1Title': 'اپنا خط منتخب کریں',
    'overview1Body': 'چھٹی، سکول، شکایت، بیانِ حلفی، بینک اور پولیس کے خطوط، سب ایک جگہ۔',
    'overview2Title': 'مختصر فارم پُر کریں',
    'overview2Body': 'صرف نام، تاریخیں اور چند تفصیلات۔ آپ کی معلومات اگلی بار کے لیے محفوظ رہیں گی۔',
    'overview3Title': 'شیئر، پرنٹ یا محفوظ کریں',
    'overview3Body': 'اردو یا انگریزی میں درست انداز کا خط حاصل کریں اور واٹس ایپ پر بھیجیں۔',
    'offline': 'انٹرنیٹ کے بغیر',
    'help': 'طریقہ کار',
    'categories': 'اقسام',
    'letterSingular': 'خط',
    'letterPlural': 'خطوط',
    'soon': 'جلد آ رہا ہے',
    'chooseLetter': 'خط منتخب کریں',
    'chooseLanguage': 'اپنی زبان منتخب کریں',
    'homeQuestion': 'آپ کیا لکھنا چاہتے ہیں؟',
    'language': 'زبان',
    'comingSoon': 'یہاں جلد مزید خطوط شامل کیے جائیں گے۔',
    'loadError': 'خطوط لوڈ نہیں ہو سکے۔',
    'letterLanguage': 'خط کی زبان',
    'urduTypingTip': 'اردو خط کے لیے نام اور تفصیلات اردو میں لکھیں۔',
    'makeLetter': 'خط تیار کریں',
    'pleaseFill': 'یہ خانہ پُر کریں',
    'fixErrors': 'سرخ نشان والے خانے پُر کریں',
    'cnicError': 'شناختی کارڈ نمبر اس طرح لکھیں: 12345-1234567-1',
    'phoneError': 'موبائل نمبر اس طرح لکھیں: 03001234567',
    'tapToChooseDate': 'تاریخ منتخب کرنے کے لیے دبائیں',
    'optional': 'اختیاری',
    'yourLetter': 'آپ کا خط',
    'copy': 'کاپی',
    'copied': 'خط کاپی ہو گیا',
    'whatsapp': 'واٹس ایپ',
    'noWhatsapp': 'اس فون میں واٹس ایپ موجود نہیں',
    'edit': 'تبدیل کریں',
    'about': 'ایپ کے بارے میں',
    'notAffiliated': 'درخواست ایک آزاد ایپ ہے اور اس کا کسی سرکاری ادارے سے کوئی تعلق نہیں۔',
    'disclaimerTitle': 'اعلانِ لاتعلقی',
    'disclaimerBody':
        'درخواست ایک آزاد ایپ ہے جو لوگوں کو خطوط اور درخواستیں لکھنے میں مدد کے لیے بنائی گئی ہے۔ '
            'اس کا حکومتِ پاکستان یا کسی سرکاری محکمے، دفتر یا ادارے سے کوئی تعلق نہیں، اور نہ ہی یہ ان کی طرف سے منظور شدہ ہے۔\n\n'
            'اس ایپ کے خطوط صرف عام نمونے ہیں، قانونی مشورہ نہیں۔ '
            'قواعد اور طریقہ کار ہر دفتر، شہر اور صوبے میں مختلف ہو سکتے ہیں، اس لیے کچھ بھی جمع کرانے سے پہلے متعلقہ سرکاری دفتر سے تصدیق ضرور کریں۔',
    'templateNote': 'یہ صرف ایک نمونہ ہے۔ متعلقہ سرکاری دفتر سے شرائط کی تصدیق کریں۔',
    'officialLinks': 'سرکاری ویب سائٹس',
    'officialLinksHelp': 'درست اور تازہ معلومات کے لیے سرکاری ویب سائٹس دیکھیں:',
    'linkOpenError': 'لنک نہیں کھل سکا',
  };

  String _t(String key) => (lang == 'ur' ? _ur[key] : null) ?? _en[key] ?? key;

  bool get isUrdu => lang == 'ur';

  String get appName => _t('appName');
  String get chooseLanguage => _t('chooseLanguage');
  String get homeQuestion => _t('homeQuestion');
  String get language => _t('language');
  String get comingSoon => _t('comingSoon');
  String get loadError => _t('loadError');
  String get letterLanguage => _t('letterLanguage');
  String get urduTypingTip => _t('urduTypingTip');
  String get makeLetter => _t('makeLetter');
  String get pleaseFill => _t('pleaseFill');
  String get fixErrors => _t('fixErrors');
  String get cnicError => _t('cnicError');
  String get phoneError => _t('phoneError');
  String get tapToChooseDate => _t('tapToChooseDate');
  String get optional => _t('optional');
  String get yourLetter => _t('yourLetter');
  String get copy => _t('copy');
  String get copied => _t('copied');
  String get whatsapp => _t('whatsapp');
  String get noWhatsapp => _t('noWhatsapp');
  String get edit => _t('edit');
  String get about => _t('about');
  String get notAffiliated => _t('notAffiliated');
  String get disclaimerTitle => _t('disclaimerTitle');
  String get disclaimerBody => _t('disclaimerBody');
  String get templateNote => _t('templateNote');
  String get officialLinks => _t('officialLinks');
  String get officialLinksHelp => _t('officialLinksHelp');
  String get linkOpenError => _t('linkOpenError');
  String get tagline => _t('tagline');
  String get getStarted => _t('getStarted');
  String get skip => _t('skip');
  String get next => _t('next');
  String get startWriting => _t('startWriting');
  String get overview1Title => _t('overview1Title');
  String get overview1Body => _t('overview1Body');
  String get overview2Title => _t('overview2Title');
  String get overview2Body => _t('overview2Body');
  String get overview3Title => _t('overview3Title');
  String get overview3Body => _t('overview3Body');
  String get offline => _t('offline');
  String get help => _t('help');
  String get categories => _t('categories');
  String get soon => _t('soon');
  String get chooseLetter => _t('chooseLetter');

  /// "3 letters" / "3 خطوط"
  String letterCount(int n) => '$n ${n == 1 ? _t('letterSingular') : _t('letterPlural')}';
  String get pro => _t('pro');
  String get proTagline => _t('proTagline');
  String get proBenefitSignature => _t('proBenefitSignature');
  String get proBenefitLetterhead => _t('proBenefitLetterhead');
  String get proBenefitNoFooter => _t('proBenefitNoFooter');
  String get proBenefitSupport => _t('proBenefitSupport');
  String get monthly => _t('monthly');
  String get yearly => _t('yearly');
  String get perMonth => _t('perMonth');
  String get perYear => _t('perYear');
  String get subscribe => _t('subscribe');
  String get restore => _t('restore');
  String get renewNote => _t('renewNote');
  String get proUnavailable => _t('proUnavailable');
  String get plansLoadError => _t('plansLoadError');
  String get retry => _t('retry');
  String get welcomePro => _t('welcomePro');
  String get purchaseFailed => _t('purchaseFailed');
  String get restored => _t('restored');
  String get nothingToRestore => _t('nothingToRestore');
  String get youArePro => _t('youArePro');
  String get signatureAndLetterhead => _t('signatureAndLetterhead');
  String get letterhead => _t('letterhead');
  String get letterheadHelp => _t('letterheadHelp');
  String get letterheadTitle => _t('letterheadTitle');
  String get letterheadLines => _t('letterheadLines');
  String get showOnLetters => _t('showOnLetters');
  String get signature => _t('signature');
  String get signatureHelp => _t('signatureHelp');
  String get drawSignature => _t('drawSignature');
  String get redraw => _t('redraw');
  String get delete => _t('delete');
  String get signHere => _t('signHere');
  String get clear => _t('clear');
  String get save => _t('save');
  String get saved => _t('saved');
  String get footerNote => _t('footerNote');
  String get remove => _t('remove');
  String get proBadge => _t('proBadge');

  /// "Save 40%" / "40٪ بچت"
  String savePercent(int n) => isUrdu ? '$n٪ بچت' : 'Save $n%';
  String get goodMorning => _t('goodMorning');
  String get goodAfternoon => _t('goodAfternoon');
  String get goodEvening => _t('goodEvening');
  String get searchHint => _t('searchHint');
  String get noResults => _t('noResults');
  String get popular => _t('popular');
  String get letterReady => _t('letterReady');

  /// Greeting for the time of day.
  String greeting(DateTime now) => now.hour < 12
      ? goodMorning
      : now.hour < 17
          ? goodAfternoon
          : goodEvening;

  /// "9 questions" / "9 سوالات"
  String questionCount(int n) => isUrdu ? '$n سوالات' : '$n ${n == 1 ? 'question' : 'questions'}';

  /// "4 of 9 done" / "9 میں سے 4 مکمل"
  String progress(int done, int total) => isUrdu ? '$total میں سے $done مکمل' : '$done of $total done';
}
