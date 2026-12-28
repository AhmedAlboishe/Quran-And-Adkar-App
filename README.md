<p align="center">
  <img src="store/google-play/feature-graphic-1024x500.png" alt="شعار تدبّر بجوار رسم للمسجد الأقصى وقبة الصخرة عند الشروق" width="820">
</p>

<h1 align="center">تدبّر: القرآن الكريم والأذكار</h1>

<p align="center">
  مصحف بخمس روايات، وتفسير وتلاوات، وتسميع يراجع قراءتك، وأذكار الصباح والمساء.<br>
  بلا إعلانات، ولا يحتاج إلى حساب.
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.tadabbarapp.quranandadkar"><b>التنزيل من Google Play</b></a>
  &nbsp;·&nbsp;
  <a href="#english">English</a>
</p>

<p align="center">
  <img src="store/google-play/phone/1-today.png" alt="شاشة اليوم وفيها أول سورة الإسراء فوق رسم المسجد الأقصى صباحاً" width="24%">
  <img src="store/google-play/phone/2-mushaf.png" alt="صفحة بداية سورة مريم من المصحف" width="24%">
  <img src="store/google-play/phone/4-tafsir.png" alt="نص آية الكرسي وتحته تفسيرها من تيسير الكريم الرحمن" width="24%">
  <img src="store/google-play/phone/8-night.png" alt="شاشة اليوم في المظهر الليلي وفيها آية من سورة هود" width="24%">
</p>

<div dir="rtl">

## المزايا

- **المصحف:** خمس روايات (حفص وشعبة وورش وقالون والدوري)، وتلوين أحكام التجويد، وبحث وفهرس، وعلامات بثلاثة ألوان، وتمرير تلقائي، وتحكّم في حجم الخط.
- **التفسير:** السعدي وابن كثير والطبري والقرطبي والبغوي وأكثر من عشرين كتاباً غيرها، وترجمات للمعاني بتسع لغات.
- **الكلمات:** معانيها وإعرابها وتصريفها وقراءاتها، مع سماع نطقها.
- **الاستماع:** تلاوات لعشرين قارئاً، تُشغَّل في الخلفية وتُنزَّل للاستماع دون إنترنت.
- **التسميع:** مراجعة آلية للحفظ تجري على الجهاز، ولا يُرفع الصوت إلى أي خادم.
- **الأذكار:** أذكار الاستيقاظ والصباح والمساء والنوم، وأذكار يضيفها المستخدم، وعدّاد للتسبيح.
- **كل يوم:** آية ودعاء واسم من أسماء الله الحسنى، والتاريخ الهجري والمناسبات، ومظهر نهاري وآخر ليلي.

### ما يعمل دون إنترنت

مصحف حفص وتفسير السعدي والأذكار جاهزة من أول تشغيل. أما الروايات الأخرى وبقية كتب التفسير ومعاني الكلمات ونموذج التسميع (نحو ٧٣ ميغابايت) فتُنزَّل مرة واحدة ثم تعمل دون إنترنت. وتلوين التجويد ومعاني الكلمات والتسميع متاحة مع رواية حفص وحدها.

## التشغيل

المتطلبات:

- Flutter 3.47 أو أحدث (القناة المستقرة).
- أندرويد 7.0 ‏(API 24) أو أحدث، أو iOS 15 أو أحدث.
- Git، لأن `quran_library` تُجلب من GitHub عند تعديل محدّد في `pubspec.yaml`.

</div>

```bash
git clone https://github.com/AhmedAlboishe/Quran-And-Adkar-App.git
cd Quran-And-Adkar-App
flutter pub get
flutter run
```

<div dir="rtl">

### نسخة الإصدار

أنشئ الملف `android/key.properties` بمفتاح التوقيع، ولا تُودعه في المستودع:

</div>

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

```bash
flutter build appbundle --release
```

<div dir="rtl">

## البنية

يتبع التطبيق نمط MVVM، وتُدار الحالة والاعتماديات والمسارات بمكتبة GetX. تعتمد الواجهة على نماذج العرض، ونماذج العرض على المستودعات، والمستودعات على الخدمات.

| المسار | المحتوى |
|---|---|
| `lib/app` | التطبيق ومساراته وتركيب الاعتماديات |
| `lib/ui/core` | المظهر والألوان والزخارف والعناصر المشتركة |
| `lib/ui/features` | الشاشات، ولكل قسم `views` و`view_models` و`widgets` بحسب حاجته |
| `lib/data/repositories` | مصدر البيانات لكل قسم |
| `lib/data/services` | قاعدة البيانات والتخزين والشبكة والمشاركة والاهتزاز |
| `lib/data/content` | النصوص الثابتة: الأدعية والأسماء الحسنى وأحكام التجويد |
| `lib/domain/models` | نماذج البيانات |
| `assets` | الخطوط والأيقونات والرسوم وقاعدة بيانات الأذكار |
| `store` | نصوص المتاجر وصورها |
| `test` | اختبارات البيانات ونماذج العرض والشاشات |
| `tool` | توليد صور الأيقونة وشاشة البداية |

أبرز المكتبات: [`quran_library`](https://github.com/alheekmahlib/quran_library) للمصحف والتفسير والتلاوة والتسميع، و`get`، و`sqflite`، و`dio`، و`hijri`.

## التطوير

شغّل الفحصين قبل كل إيداع:

</div>

```bash
flutter analyze
flutter test
```

<div dir="rtl">

صور الأيقونة وشاشة البداية مولّدة من هندسة الشعار، فلا تعدّلها يدوياً. لإعادة توليدها (يحتاج السكربت إلى Pillow):

</div>

```bash
python3 tool/generate_brand_images.py
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

<div dir="rtl">

## المصادر والحقوق

- خطوط المصحف ونصه وصفحاته من إنتاج [مجمع الملك فهد لطباعة المصحف الشريف](https://qurancomplex.gov.sa/quran-dev/)، وحقوقها محفوظة له. والتطبيق مستقل عن المجمع.
- المصحف والتفسير والتسميع عبر مكتبة `quran_library` (رخصة MIT)، ولموارد القرآن فيها شروط مستقلة يبيّنها ملف [NOTICE](https://github.com/alheekmahlib/quran_library/blob/16461ee8f868f657e5ab8cededd1717669ddb2b7/NOTICE). ومنها ألا تُعرض إعلانات تشغل القارئ.
- خط العناوين Reem Kufi برخصة [SIL OFL](assets/fonts/ReemKufi-OFL.txt).

## الملاحظات

أرسل اقتراحك أو مشكلتك من «الملاحظات» في إعدادات التطبيق، أو افتح [بلاغاً في GitHub](https://github.com/AhmedAlboishe/Quran-And-Adkar-App/issues).

</div>

---

## English

**Tadabbur** is a Quran and adhkar app built with Flutter for Android and iOS. The interface is in Arabic. It has no ads and needs no account.

- Mushaf in five riwayat (Hafs, Shu'bah, Warsh, Qalun, al-Duri), with color-coded tajweed for Hafs
- More than twenty books of tafsir, and translations in nine languages
- Twenty reciters, with background playback and offline downloads
- A memorization check that runs on the device and never uploads audio
- Morning, evening, waking and sleep adhkar, plus your own

Run it with Flutter 3.47 or later:

```bash
flutter pub get
flutter run
```

The code follows MVVM: `lib/ui` holds the screens and view models, `lib/data` the repositories and services, and `lib/domain` the models. Run `flutter analyze` and `flutter test` before committing.

The Mushaf fonts and pages are the work of the King Fahd Glorious Quran Printing Complex. This app is independent of the Complex.
