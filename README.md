# دنگی (Dongi)

اپلیکیشن فارسی برای انتخاب تصادفی کسی که باید حساب را بدهد و تقسیم دنگ دورهمی.

وقتی گروهی از دوستان دور هم هستند و نمی‌دانند حساب با کیست، دنگی با یک چرخ هیجان‌انگیز
این کار را انجام می‌دهد؛ با صدا و لرزش، و ثبت نتیجه در تاریخچه و آمار.

- **پلتفرم:** اندروید (کد برای iOS هم قابل استفاده است)
- **زبان و جهت:** فارسی، راست‌به‌چپ (RTL)
- **اینترنت:** فقط برای لینک اشتراکی «تقسیم دنگ»؛ چرخ، تاریخچه و کارت نتیجه آفلاین کار می‌کنند
- **تکنولوژی:** Flutter + Riverpod + Hive
- **سازنده:** مازیار کلاگر

---

## راه‌اندازی

پروژه‌ی اندروید (`android/`) در مخزن هست، پس فقط زنجیره‌ی ابزار لازم است:

```bash
flutter pub get
flutter run
```

### پیش‌نیازها

- Flutter 3.50 (Dart 3.14) — با همین نسخه تست و بیلد شده است
- JDK 17 یا بالاتر برای Gradle (با JDK 21 تست شده). اگر فلاتر JDK قدیمی پیدا کرد:
  `flutter config --jdk-dir="مسیر JDK"`
- Android SDK به‌همراه NDK نسخه‌ی `28.2.13676358` (افزونه‌ی `path_provider_android`
  به‌خاطر `jni` کد بومی دارد، پس این NDK لازم است)

### شبکه‌های محدود (مثل ایران)

مخزن Maven گوگل (`dl.google.com`) در دسترس نیست. برای همین در
`android/settings.gradle.kts` و `android/build.gradle.kts` یک آینه
(`maven.aliyun.com`) پیش از `google()` اضافه شده است.

اگر بیلد داخلی خود Flutter هم گیر کرد، فایل `~/.gradle/init.gradle` همان آینه را به
همه‌ی بیلدهای Gradle می‌دهد:

```groovy
beforeSettings { settings ->
    settings.pluginManagement.repositories {
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/public' }
        gradlePluginPortal()
    }
    settings.dependencyResolutionManagement.repositories {
        maven { url 'https://maven.aliyun.com/repository/google' }
        maven { url 'https://maven.aliyun.com/repository/public' }
    }
}

allprojects {
    buildscript {
        repositories {
            maven { url 'https://maven.aliyun.com/repository/google' }
            maven { url 'https://maven.aliyun.com/repository/public' }
        }
    }
}
```

خود NDK هم از آینه‌ی
[تنسنت](https://mirrors.cloud.tencent.com/AndroidSDK/android-ndk-r28c-windows.zip)
قابل دانلود است؛ کافی است داخل `NDK` در مسیر
`Android/Sdk/ndk/28.2.13676358` باز شود.

## ساخت خروجی نصبی

```bash
flutter build apk --release
# خروجی: build/app/outputs/flutter-apk/app-release.apk
```

اگر فایل `android/key.properties` وجود داشته باشد، خروجی با کلید انتشار امضا می‌شود؛
وگرنه با کلید دیباگ. ساختار `key.properties`:

```properties
storeFile=مسیر فایل jks
storePassword=...
keyAlias=...
keyPassword=...
```

این فایل و فایل `.jks` در `.gitignore` هستند و نباید در مخزن قرار بگیرند.

### آیکون و اسپلش

تصاویر آماده در `assets/icon/` هستند و تنظیماتشان در انتهای `pubspec.yaml` است.
اگر تصاویر را عوض کردی، دوباره تولید کن:

```bash
dart run flutter_launcher_icons      # آیکون (معمولی + آداپتیو اندروید)
dart run flutter_native_splash:create # اسپلش اندروید ۱۲ و نسخه‌های قدیمی‌تر
```

| فایل | کاربرد |
|---|---|
| `assets/icon/icon_source.png` | تصویر مرجع طراحی (مربع، شفاف بیرون گوشه‌های گرد) |
| `assets/icon/icon.png` | آیکون اصلی ۱۰۲۴×۱۰۲۴ |
| `assets/icon/icon_background.png` | پس‌زمینه‌ی آیکون آداپتیو (رنگ `#2C0162` هماهنگ با آیکون) |
| `assets/icon/icon_foreground.png` | لایه‌ی جلویی آیکون آداپتیو اندروید |
| `assets/icon/splash_logo.png` | لوگوی اسپلش |
| `assets/icon/splash_logo_android12.png` | لوگوی اسپلش برای اندروید ۱۲ به بالا (حاشیه‌ی بیشتر) |

همه‌ی این فایل‌ها با `python tool/make_icons.py` از `icon_source.png` ساخته می‌شوند:
سفیدی و شفافیت گوشه‌ها تمیز می‌شود، آیکون مربع ۱۰۲۴، لایه‌ی آداپتیو با ۷۲٪ کادر
و لوگوی اسپلش (روی پس‌زمینه‌ی `#2C0162`) تولید می‌شود. سپس `dart run flutter_launcher_icons` و
`dart run flutter_native_splash:create` فایل‌های `android/app/src/main/res` را می‌سازند.

### تست‌ها

```bash
flutter test
```

| فایل | موضوع |
|---|---|
| `test/spin_math_test.dart` | ریاضیات چرخ: توقف دقیق روی نفر انتخاب‌شده، ایندکس زیر اشاره‌گر |
| `test/jalali_test.dart` | تبدیل تاریخ شمسی، طول ماه‌ها و کبیسه‌ها |
| `test/format_test.dart` | ارقام فارسی، جداکننده‌ی هزارگان و تبدیل مبلغ |
| `test/widget_test.dart` | نمایش و حذف چیپ نفرات |
| `test/share_card_test.dart` | چیدمان کارت نتیجه با اسم بلند، ۸ نفر، سه سبک و دو نسبت تصویر |

---

## کارت نتیجه‌ی قابل اشتراک‌گذاری

در صفحه‌ی نتیجه، دکمه‌ی «اشتراک‌گذاری نتیجه» یک bottom sheet باز می‌کند: پیش‌نمایش کارت،
انتخاب نسبت (۱:۱ یا استوری ۹:۱۶) و انتخاب یکی از سه سبک رنگی (بنفش، شبانه، غروب —
انتخاب کاربر ذخیره می‌شود). سپس می‌توان کارت را با `share_plus` فرستاد یا با `gal`
در گالری ذخیره کرد.

تصویر با `RepaintBoundary` و `toImage(pixelRatio: 3)` ساخته می‌شود؛ یعنی خروجی مربع
۱۰۸۰×۱۰۸۰ پیکسل است. جمله‌ی روی کارت از `lib/utils/share_messages.dart` و به‌صورت
تصادفی انتخاب می‌شود و موضوع حساب («دنگ چی») هم داخل جمله می‌آید.

---

## حالت‌های بازی

**چرخ:** چرخ می‌چرخد و روی یک نفر می‌ایستد؛ همان نفر بازنده است و باید حساب کند.

**حذفی:** در هر دور یک نفر «نجات» پیدا می‌کند و از بازی خارج می‌شود (روی چرخ خاکستری
و با برچسب نجات‌یافته نشان داده می‌شود). دورها ادامه پیدا می‌کنند تا یک نفر بماند؛
نفر آخر بازنده است.

نکته‌ی مهم: نفر بازنده **قبل از شروع انیمیشن** با `Random.secure()` انتخاب می‌شود و
چرخ طوری می‌چرخد که دقیقاً روی همان نفر بایستد (توقف نمایشی است، نه تصادفی).

---

## صفحه‌ها

| صفحه | امکانات |
|---|---|
| خانه | شروع بازی جدید، تاریخچه و آمار، تنظیمات |
| نفرات | افزودن/حذف اسم، اعتبارسنجی ۲ تا ۸ نفر، جلوگیری از اسم تکراری و خالی، لیست افراد ذخیره‌شده، انتخاب حالت بازی، موضوع حساب («دنگ چی») و مبلغ — هر دو اختیاری |
| بازی | چرخ با رسم `CustomPainter`، چرخش با کند شدن تدریجی، تیک صدا/لرزش، شمارش دورها و نجات‌یافته‌ها |
| نتیجه | نمایش بازنده با کانفتی، موضوع حساب، «بازی دوباره»، خانه، اشتراک‌گذاری نتیجه، ثبت خودکار در تاریخچه |
| تاریخچه و آمار | فهرست بازی‌های قبلی با تاریخ شمسی، رتبه‌بندی «کی بیشتر از همه حساب کرده»، نمودار میله‌ای، پاک کردن تاریخچه با تأیید |
| تنظیمات | صدا، لرزش، حالت نمایش (سیستم/روشن/تاریک)، مدیریت افراد ذخیره‌شده، درباره‌ی اپ |

---

## صداها و لرزش

| لحظه | صدا | لرزش |
|---|---|---|
| زدن دکمه‌ی چرخش | `start.wav` | لرزش کوتاه |
| عبور اشاره‌گر از هر قسمت | `tick.wav` | لرزش بسیار سبک |
| توقف چرخ | `stop.wav` | لرزش قوی |
| اعلام بازنده | `win.wav` | لرزش متوسط |
| نجات یافتن (حذفی) | `safe.wav` | لرزش کوتاه |

صداها به‌صورت برنامه‌نویسی‌شده ساخته شده‌اند؛ برای ساخت دوباره‌شان:

```bash
node tool/generate_sounds.mjs
```

هر دو قابلیت از صفحه‌ی تنظیمات خاموش‌شدنی هستند و به‌صورت محلی ذخیره می‌شوند.
لرزش با `HapticFeedback` فلاتر پیاده شده است، پس به پکیج جداگانه یا مجوز اندروید
نیازی ندارد.

---

## ساختار پروژه

```
lib/
 ├─ main.dart                  نقطه‌ی ورود، RTL، تم، راه‌اندازی Hive
 ├─ models/                    Player، GameRecord، GameMode
 ├─ providers/                 Riverpod: تنظیمات، افراد ذخیره‌شده، تاریخچه، آمار
 ├─ services/                  ذخیره‌سازی (Hive)، صدا و لرزش
 ├─ logic/spin_math.dart       ریاضیات چرخ (قابل تست و مستقل از UI)
 ├─ screens/                   خانه، نفرات، بازی، نتیجه، تاریخچه، تنظیمات
 ├─ widgets/                   چرخ (CustomPainter)، چیپ‌ها
 ├─ theme/                     رنگ‌ها و تم روشن/تاریک
 └─ utils/                     رشته‌های فارسی، تاریخ شمسی، قالب‌بندی اعداد
assets/
 ├─ fonts/                     وزیرمتن (Regular، Medium، Bold)
 ├─ icon/                      آیکون اپ و لوگوی اسپلش
 └─ sounds/                    تیک، شروع، توقف، شادی، نجات
tool/generate_sounds.mjs       ساخت فایل‌های صوتی
test/                          تست‌های واحد و ویجت
```

همه‌ی متن‌های اپ در `lib/utils/strings.dart` جمع شده‌اند تا تغییرشان آسان باشد.
تاریخ شمسی بدون پکیج بیرونی و با الگوریتم استاندارد جلالی در `lib/utils/jalali.dart`
پیاده شده است.

---

## فایل‌های انتشار

- APK امضاشده: `build/app/outputs/flutter-apk/app-release.apk`
- آیکون آماده‌ی آپلود در استورها: `store/dongi-icon-1024.png` (مربع ۱۰۲۴×۱۰۲۴، بدون شفافیت)
- متن توضیحات فروشگاه: `store/myket-description.md`
- اسکرین‌شات‌های فروشگاه (۹:۱۶، ۱۰۸۰×۱۹۲۰): `store/screenshots/` — با `python tool/make_store_screenshots.py` از تصاویر خام ساخته می‌شوند

## مجوز فونت

فونت [وزیرمتن](https://github.com/rastikerdar/vazirmatn) با مجوز OFL منتشر شده است.
