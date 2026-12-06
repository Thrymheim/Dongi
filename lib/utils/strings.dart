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
      'دنگی برای انتخاب تصادفی کسی است که باید حساب را بدهد و برای تقسیم دنگ '
      'دورهمی. همه‌ی اطلاعات روی همین گوشی ذخیره می‌شود؛ اینترنت فقط وقتی '
      'لازم است که برای دنگ مشترک لینک بسازی.';
  static const String version = 'نسخه';
  static const String appVersion = '۱.۱.۰';
  static const String nameUpdated = 'اسم ویرایش شد';

  // تقسیم دنگ
  static const String splitModeTitle = 'تقسیم دنگ';
  static const String splitBillsTitle = 'دنگ‌های من';
  static const String splitNewBill = 'دنگ جدید';
  static const String splitDetailTitle = 'دنگ مشترک';
  static const String splitNoBills = 'هنوز دنگی نساختی';
  static const String splitNoBillsHint = 'اولین صورتحساب مشترک رو بساز';
  static const String splitTitleLabel = 'بابت چی؟';
  static const String splitTitleHint = 'مثلاً شام، کافه، تاکسی';
  static const String splitDefaultTitle = 'دنگ';
  static const String splitTotalLabel = 'مبلغ کل';
  static const String splitTotalHint = 'مثلاً ۵۰۰,۰۰۰';
  static const String splitTotalError = 'مبلغ کل رو وارد کن';
  static const String splitNamesError = 'اسم همه‌ی نفرات رو بنویس';
  static const String splitPeopleLabel = 'تعداد نفرات';
  static const String splitPersonLabel = 'اسم نفر';
  static const String splitPerPerson = 'سهم هر نفر';
  static const String splitRoundNote =
      'باقی‌مانده‌ی تقسیم (چند تومان) به نفرات اول اضافه شد تا جمع سهم‌ها دقیقاً '
      'برابر مبلغ کل باشد.';
  static const String splitCreate = 'ساخت دنگ';
  static const String splitChecklist = 'وضعیت پرداخت';
  static const String splitPaidCount = 'پرداخت‌شده';
  static const String splitCollected = 'جمع‌آوری‌شده';
  static const String splitRemaining = 'باقی‌مانده';
  static const String splitUnpaid = 'هنوز پرداخت نکرده';
  static const String splitAllPaid = 'همه حساب کردن 🎉';
  static const String splitTracking = 'شماره پیگیری';
  static const String splitNoTracking = 'بدون شماره پیگیری؛ برای ثبت بزن';
  static const String splitTrackingHint = 'مثلاً ۱۲۳۴۵۶۷۸';
  static const String splitTrackingSaved = 'شماره پیگیری ذخیره شد';
  static const String splitClearTracking = 'پاک کردن';
  static const String splitShareButton = 'فرستادن برای دوستان';
  static const String splitSyncCreate = 'ساختن لینک و فرستادن';
  static const String splitSyncSendLink = 'فرستادن لینک';
  static const String splitSyncRefresh = 'بروزرسانی وضعیت';
  static const String splitSyncCopyLink = 'کپی لینک';
  static const String splitSyncLinkCopied = 'لینک کپی شد';
  static const String splitSyncError = 'ساخت لینک ممکن نشد؛ اتصال اینترنت را چک کن';
  static const String splitSyncOffline = 'به‌روزرسانی نشد؛ اتصال اینترنت را چک کن';
  static const String splitSyncNote =
      'با این لینک، تیک‌ها و شماره پیگیری‌ها بین همه همگام می‌شود. بدون اینترنت، '
      'تغییرها فقط روی همین گوشی می‌مانند.';
  static const String splitShareSubject = 'دنگ مشترک';
  static const String splitDelete = 'حذف دنگ';
  static const String splitDeleteConfirm =
      'این دنگ و وضعیت پرداخت‌هاش حذف بشه؟ این کار برگشت‌پذیر نیست.';
  static const String splitOfflineNote =
      'بدون لینک، وضعیت پرداخت‌ها فقط روی همین گوشی ذخیره می‌شود. برای همگام شدن '
      'با بقیه، لینک بساز.';

  static String playerCount(int count) => '${formatNumber(count)} $playerCountLabel';
  static String roundNumber(int round) => '$roundTitle ${formatNumber(round)}';
  static const String roundTitle = 'دور';
  static String rescuedCount(int count) => '${formatNumber(count)} نفر نجات یافته';
  static String times(int count) => '${formatNumber(count)} $timesLabel';
}
