# دنگی (Dongi)

اپلیکیشن فارسی و آفلاین برای انتخاب تصادفی کسی که باید حساب را بدهد.

وقتی گروهی از دوستان دور هم هستند و نمی‌دانند حساب با کیست، دنگی با یک چرخ هیجان‌انگیز
این کار را انجام می‌دهد؛ با صدا و لرزش، و ثبت نتیجه در تاریخچه و آمار.

- **پلتفرم:** اندروید (کد برای iOS هم قابل استفاده است)
- **زبان و جهت:** فارسی، راست‌به‌چپ (RTL)
- **اینترنت:** لازم ندارد؛ همه‌چیز روی گوشی ذخیره می‌شود
- **تکنولوژی:** Flutter + Riverpod + Hive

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

این نسخه با کلید دیباگ امضا می‌شود؛ برای انتشار در گوگل‌پلی باید کلید اختصاصی خودت را
در `android/app/build.gradle.kts` تنظیم کنی.

### آیکون و اسپلش

تصاویر آماده در `assets/icon/` هستند و تنظیماتشان در انتهای `pubspec.yaml` است.
اگر تصاویر را عوض کردی، دوباره تولید کن:

```bash
dart run flutter_launcher_icons      # آیکون (معمولی + آداپتیو اندروید)
dart run flutter_native_splash:create # اسپلش اندروید ۱۲ و نسخه‌های قدیمی‌تر
```

| فایل | کاربرد |
|---|---|
| `assets/icon/icon.png` | آیکون اصلی ۱۰۲۴×۱۰۲۴ (چرخ روی پس‌زمینه‌ی `#6C4DF6`) |
| `assets/icon/icon_foreground.png` | لایه‌ی جلویی آیکون آداپتیو اندروید |
| `assets/icon/splash_logo.png` | لوگوی اسپلش |
| `assets/icon/splash_logo_android12.png` | لوگوی اسپلش برای اندروید ۱۲ به بالا (حاشیه‌ی بیشتر) |
| `assets/icon/icon_master.png` | تصویر مرجع تولیدشده |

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

## باقی‌مانده

- کلید امضای اختصاصی برای انتشار در گوگل‌پلی و ساخت `flutter build appbundle --release`

## مجوز فونت

فونت [وزیرمتن](https://github.com/rastikerdar/vazirmatn) با مجوز OFL منتشر شده است.
