# رفع هشدار Play Protect برای دنگی

> **توجه:** این متن برای APK نسخه‌ی ۱.۰.۰ (هش `fd3f2de0…`) نوشته شده که مجوز
> INTERNET نداشت. از نسخه‌ی ۱.۱.۰ مجوز اینترنت برای همگام‌سازی «لینک دنگ مشترک»
> اضافه شده؛ اگر برای نسخه‌ی جدید درخواست می‌فرستی، جمله‌های «بدون اینترنت» را به
> این شکل عوض کن: «اینترنت فقط برای لینک اختیاری تقسیم دنگ استفاده می‌شود؛ بدون
> آن، اپ کامل آفلاین کار می‌کند.»

## این هشدار چیست؟

دیالوگ «App blocked to protect your device / Play Protect hasn't seen an app from this
developer before» یعنی گوگل این برنامه یا کلید امضای آن را قبلاً ندیده است. این هشدار
برای تقریباً همه‌ی اولین نسخه‌های برنامه‌هایی که بیرون از گوگل‌پلی توزیع می‌شوند
دیده می‌شود و به معنی شناسایی بدافزار نیست؛ خود دیالوگ گزینه‌ی «Install anyway» دارد.

مشخصات نسخه‌ی ارسالی به مایکت (برای درج در فرم‌ها):

| مورد | مقدار |
|---|---|
| Package name | `ir.maziarkalagar.dongi` |
| SHA-256 فایل APK | `fd3f2de0365ecd26494e04bed5bfbfa2b6dbc729c3729f1fb45de1cb43d5f106` |
| Version | `1.0.0` (versionCode 1) |
| SHA-256 گواهی امضا | `97056AA2AB4F36DD825BC18D357A2884267CC08C5715DAC53BC90E09C7318CE4` |
| SHA-1 گواهی امضا | `15806F3D1E46F68BE84E4918C087FBF403F9826C` |
| امضا | APK Signature Scheme v2، تک‌امضا، کلید انتشار (نه دیباگ) |
| minSdk / targetSdk | 24 / 36 |
| مجوزها | فقط `WRITE_EXTERNAL_STORAGE` و `READ_EXTERNAL_STORAGE` با `maxSdkVersion=29` (ذخیره‌ی کارت نتیجه در گالری) — بدون اینترنت، دوربین، موقعیت، مخاطبین، SMS |

## کارهایی که باید انجام شود

1. روی گوشی تست، در همان دیالوگ «Install anyway» را بزن تا برنامه نصب شود؛ بعد از نصب
   در Google Play → Play Protect → Scan/اسکن، اجازه بده نسخه به گوگل ارسال و اسکن شود.
2. فرم تجدیدنظر Play Protect را پر کن: <https://support.google.com/googleplay/android-developer/contact/protectappeals>
   (با حساب گوگل؛ پاسخ‌ها فقط انگلیسی است — متن پایین را بچسبان و لینک APK از ریلیز
   گیت‌هاب یا فایل APK را ضمیمه کن.)
3. اگر بعد از چند روز جوابی نیامد یا هشدار ماند، مطمئن‌ترین راه بلندمدت این است که
   برنامه در Google Play (حتی internal/closed testing) ثبت شود تا گوگل توسعه‌دهنده و
   کلید امضا را بشناسد. از ژانویه ۲۰۲۷ هم برای توزیع بیرون از پلی، ثبت هویت
   توسعه‌دهنده (Android Developer Verification) الزامی می‌شود.

## متن فارسی برای کادر «توضیحات برای کارشناس» مایکت

> سلام. هشدار Play Protect که برای این نسخه دیده می‌شود از نوع «Play Protect
> hasn't seen an app from this developer before» است؛ یعنی گوگل این کلید امضا را
> قبلاً ندیده و این پیام به معنی شناسایی بدافزار نیست. برای اولین نسخه‌ی همه‌ی
> برنامه‌هایی که بیرون از Google Play توزیع می‌شوند نمایش داده می‌شود و خودش گزینه‌ی
> «Install anyway» دارد. درخواست تجدیدنظر در فرم رسمی Play Protect گوگل ثبت شد.
>
> مشخصات نسخه:
> - بسته: `ir.maziarkalagar.dongi`، نسخه ۱.۰.۰ (versionCode 1)
> - امضا با کلید انتشار اختصاصی و APK Signature Scheme v2 (نه کلید دیباگ)
> - targetSdk 36، minSdk 24
> - مجوزها: فقط `WRITE_EXTERNAL_STORAGE` و `READ_EXTERNAL_STORAGE` با
>   `maxSdkVersion=29` و صرفاً برای ذخیره‌ی تصویر «کارت نتیجه» در گالری؛ بدون
>   INTERNET، دوربین، موقعیت، مخاطبین، SMS یا دسترسی‌پذیری
> - کاملاً آفلاین؛ همه‌ی داده‌ها (اسم‌ها، تاریچه، تنظیمات) فقط در حافظه‌ی خصوصی
>   برنامه روی گوشی ذخیره می‌شود و هیچ اطلاعاتی جمع‌آوری یا ارسال نمی‌شود.
>
> خواهشمندم بررسی و انتشار نسخه انجام شود.

## فیلد «Additional information» فرم تجدیدنظر

> App: Dongi, package `ir.maziarkalagar.dongi`, version 1.0.0 (versionCode 1).
> A small offline utility that randomly picks which person in a group pays the
> bill. The prompt users see is "Play Protect hasn't seen an app from this
> developer before"; I believe this is the unknown-app/developer state rather
> than a PHA classification, so I am requesting verification and allowlisting
> for distribution through a third-party store (Myket).
>
> - No network access: the release manifest has no INTERNET permission, and the
>   APK contains no networking, advertising, analytics or billing SDKs.
> - Only permissions: WRITE_EXTERNAL_STORAGE and READ_EXTERNAL_STORAGE, both with
>   maxSdkVersion="29", used solely to save a generated share image to the
>   gallery on Android 10 and lower. No gallery files are read, and nothing is
>   requested on Android 11+.
> - No SMS, call log, accessibility, notification-listener, location, camera,
>   microphone or contacts access; no dynamically loaded code.
> - All data (names, history, settings) stays in app-private local storage;
>   nothing is collected or transmitted.
> - Signed with a dedicated release key (APK Signature Scheme v2, not debug),
>   targetSdkVersion 36, minSdkVersion 24.
> - APK SHA-256: fd3f2de0365ecd26494e04bed5bfbfa2b6dbc729c3729f1fb45de1cb43d5f106

## متن انگلیسی درخواست تجدیدنظر

> Hello,
>
> I am the developer of the Android app "Dongi" (package name:
> `ir.maziarkalagar.dongi`, version 1.0.0, versionCode 1), a small offline utility
> that randomly picks which friend pays the bill at a gathering. Users install it
> from third-party stores (Myket) and it shows the Play Protect warning "Play
> Protect hasn't seen an app from this developer before", which blocks the
> install for users who do not tap "Install anyway".
>
> About the app:
> - It is fully offline: the release manifest does not request the INTERNET
>   permission, and the app contains no networking, billing, advertising or
>   analytics SDKs.
> - All user data (player names, game history, settings) is stored locally in the
>   app's private storage; nothing is collected, transmitted or shared.
> - The only permissions declared are WRITE_EXTERNAL_STORAGE and
>   READ_EXTERNAL_STORAGE, both limited to `maxSdkVersion="29"`, and they are used
>   solely to save a generated share image ("result card") to the user's gallery
>   on Android 10 and lower. No gallery files are read. On Android 11+ no storage
>   permission is requested at all.
> - It requests no SMS, call log, accessibility, notification-listener, location,
>   camera, microphone or contacts permissions, and there is no dynamically
>   loaded code.
> - It is signed with a dedicated release key (APK Signature Scheme v2), not a
>   debug key. Certificate SHA-256:
>   97056AA2AB4F36DD825BC18D357A2884267CC08C5715DAC53BC90E09C7318CE4
> - targetSdkVersion is 36 and minSdkVersion is 24.
>
> The app follows the Mobile Unwanted Software principles and is not a
> Potentially Harmful Application. I would be grateful if you could verify the
> build and clear the Play Protect warning so that it can be distributed through
> a legitimate third-party store.
>
> APK: <link to the signed APK>
>
> Thank you.
