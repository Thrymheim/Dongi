// همه‌ی متن‌های اپ در یک فایل مرکزی (برای تغییر آسان)
import 'format.dart';

class AppStrings {
  AppStrings._();

  // عمومی
  static const String appName = 'دنگی';
  static const String tagline = 'امشب حساب با کیه؟';
  static const String newGame = 'شروع بازی جدید';
  static const String historyAndStats = 'تاریخچه و آمار';
  static const String settings = 'تنظیمات';
  static const String cancel = 'انصراف';
  static const String confirm = 'تأیید';
  static const String save = 'ذخیره';
  static const String delete = 'حذف';

  // صفحه‌ی نفرات
  static const String playersTitle = 'نفرات بازی';
  static const String nameHint = 'اسم نفر جدید...';
  static const String add = 'افزودن';
  static const String emptyNameError = 'اسم نمی‌تونه خالی باشه';
  static const String duplicateNameError = 'این اسم قبلاً اضافه شده';
  static const String minPlayersError = 'حداقل ۲ نفر لازمه';
  static const String maxPlayersError = 'حداکثر ۸ نفر می‌تونن بازی کنن';
  static const String savedPlayers = 'افراد ذخیره‌شده';
  static const String savedPlayersEmpty = 'هنوز کسی ذخیره نشده';
  static const String modeLabel = 'حالت بازی';
  static const String modeWheel = 'چرخ';
  static const String modeElimination = 'حذفی';
  static const String modeWheelHint = 'چرخ می‌چرخه و یک نفر بازنده می‌شه';
  static const String modeEliminationHint = 'هر دور یک نفر نجات پیدا می‌کنه، نفر آخر بازنده‌ست';
  static const String potFieldLabel = 'دنگ چی؟ (اختیاری)';
  static const String potFieldHint = 'مثلاً شام، کافه، تاکسی';
  static const String potPrefix = 'دنگ ';
  static const String amountLabel = 'مبلغ حساب (اختیاری)';
  static const String amountHint = 'مثلاً ۵۰۰,۰۰۰';
  static const String startGame = 'شروع';
  static const String clearAll = 'پاک کردن همه';
  static const String playerCountLabel = 'نفر';

  // صفحه‌ی بازی
  static const String spin = 'بچرخون';
  static const String spinning = 'در حال چرخش...';
  static const String round = 'دور';
  static const String rescuedTag = 'نجات یافت';
  static const String rescuedMessage = 'نجات یافت و از بازی خارج شد';
  static const String remainingPlayers = 'باقی‌مانده‌ها';

  // صفحه‌ی نتیجه
  static const String resultTitle = 'نتیجه';
  static String loserMessage(String name) => 'امشب حساب با $name است!';
  static const String playAgain = 'بازی دوباره';
  static const String home = 'خانه';
  static const String share = 'اشتراک‌گذاری نتیجه';
  static const String shareSubject = 'نتیجه‌ی دنگی';
  static const String sharing = 'در حال باز کردن پنجره‌ی اشتراک‌گذاری...';

  // کارت نتیجه‌ی قابل اشتراک‌گذاری
  static const String shareCardTitle = 'کارت نتیجه';
  static const String shareCardHint = 'یک تصویر از نتیجه بساز و برای دوستانت بفرست';
  static const String cardStyleLabel = 'سبک کارت نتیجه';
  static const String cardStyleBrand = 'بنفش';
  static const String cardStyleMidnight = 'شبانه';
  static const String cardStyleSunset = 'غروب';
  static const String cardSquare = 'مربع ۱:۱';
  static const String cardStory = 'استوری ۹:۱۶';
  static const String cardSend = 'ارسال';
  static const String cardSave = 'ذخیره در گالری';
  static const String cardBuilding = 'در حال ساخت تصویر...';
  static const String cardSaved = 'کارت در گالری ذخیره شد';
  static const String cardSaveDenied = 'اجازه‌ی ذخیره در گالری داده نشد';
  static const String cardError = 'ساخت تصویر ممکن نشد؛ دوباره امتحان کن';
  static const String cardFooter = 'با دنگی انتخاب شد';

  // تاریخچه
  static const String historyTitle = 'تاریخچه و آمار';
  static const String noHistory = 'هنوز بازی‌ای ثبت نشده';
  static const String noHistoryHint = 'نتیجه‌ی اولین بازی اینجا ذخیره می‌شه';
  static const String totalGames = 'کل بازی‌ها';
  static const String totalPlayersLabel = 'مجموع نفرات';
  static const String whoPaidMost = 'کی بیشتر از همه حساب کرده؟';
  static const String timesLabel = 'بار';
  static const String chartTitle = 'نمودار تعداد پرداخت‌ها';
  static const String clearHistory = 'پاک کردن تاریخچه';
  static const String clearHistoryConfirm = 'همه‌ی تاریخچه پاک بشه؟ این کار برگشت‌پذیر نیست.';
  static const String historyCleared = 'تاریخچه پاک شد';
  static const String participants = 'شرکت‌کنندگان';
  static const String loserLabel = 'بازنده';
  static const String amountLabelShort = 'مبلغ';
  static const String notRecorded = 'ثبت نشده';

  // تنظیمات
  static const String settingsTitle = 'تنظیمات';
  static const String sound = 'صدا';
  static const String soundHint = 'صدای چرخش و نتیجه';
  static const String vibration = 'لرزش';
  static const String vibrationHint = 'لرزش هنگام چرخش و نتیجه';
  static const String themeTitle = 'حالت نمایش';
  static const String themeSystem = 'سیستم';
  static const String themeLight = 'روشن';
  static const String themeDark = 'تاریک';
  static const String managePlayers = 'مدیریت افراد ذخیره‌شده';
  static const String managePlayersEmpty = 'لیست خالیه';
  static const String savedPlayersAddHint = 'اسم جدید...';
  static const String savedPlayersFull = 'حداکثر ۱۰ نفر ذخیره می‌شن';
  static const String savedPlayersDuplicate = 'این اسم قبلاً ذخیره شده';
  static const String savedPlayerAdded = 'اسم ذخیره شد';
  static const String editName = 'ویرایش اسم';
  static const String about = 'درباره‌ی دنگی';
  static const String madeBy = 'ساخته شده توسط مازیار کلاگر';
  static const String aboutText =
      'دنگی یک اپ آفلاین برای انتخاب تصادفی کسی است که باید حساب را بدهد. '
      'همه‌ی اطلاعات روی همین گوشی ذخیره می‌شود و اپ به اینترنت نیازی ندارد.';
  static const String version = 'نسخه';
  static const String nameUpdated = 'اسم ویرایش شد';

  static String playerCount(int count) => '${formatNumber(count)} $playerCountLabel';
  static String roundNumber(int round) => '$roundTitle ${formatNumber(round)}';
  static const String roundTitle = 'دور';
  static String rescuedCount(int count) => '${formatNumber(count)} نفر نجات یافته';
  static String times(int count) => '${formatNumber(count)} $timesLabel';
}
