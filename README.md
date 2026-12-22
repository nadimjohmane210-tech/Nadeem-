# NADEEM — تطبيق تواصل اجتماعي متكامل (Flutter + Supabase)

تطبيق **NADEEM** هو مشروع تواصل اجتماعي موحد مبني بـ **Flutter (Dart)** و**Supabase (PostgreSQL, Auth, Storage, Realtime)**، مصمم ليعمل وفق الهوية البصرية الفيروزية المعتمدة مع دعم كامل للعربية (`RTL`) والإنجليزية (`LTR`)، وإمكانية بناء `APK` سحابياً عبر **GitHub Actions** دون الحاجة لجهاز كمبيوتر.

---

## الهوية البصرية والنمط المعتمد
* **الأيقونة والشعار:** إطار زجاجي فيروزي متوهج يتوسطه حرف **N** أبيض بارز، تعلوه 3 شخصيات بألوان سماوي/أزرق وبنفسجي وبرتقالي مع قوس متدرج ونجمة.
* **الواجهات:** تدرجات فيروزية ناعمة في الترويسات، بطاقات بحواف ناعمة، شريط تنقل سفلي يضم زر `+` بارز للنشر، وتباين واضح في الوضع الفاتح والداكن والتلقائي.

## بناء APK
يمكن بناء نسخة معاينة تعمل دون إعداد Supabase:
```sh
flutter pub get
flutter test
flutter build apk --release
```
الناتج هو `build/app/outputs/flutter-apk/app-release.apk`. عند توفير `SUPABASE_URL` و`SUPABASE_ANON_KEY` كـ `--dart-define`، يتصل التطبيق بمشروع Supabase؛ بدونها يبدأ في وضع المعاينة باستخدام المنشورات التجريبية.

---

## البنية البرمجية للمشروع
```text
nadeem/
├── .github/workflows/build_apk.yml
├── .env.example
├── pubspec.yaml
├── README.md
├── supabase/migrations/
│   ├── 001_nadeem_schema.sql
│   ├── 002_nadeem_rls_and_storage.sql
│   └── 003_nadeem_triggers.sql
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/app_colors.dart
│   │   ├── providers/app_settings_provider.dart
│   │   └── theme/app_theme.dart
│   ├── models/post_model.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── feed_service.dart
│   │   └── sound_service.dart
│   ├── features/
│   │   ├── auth/presentation/
│   │   ├── home/presentation/
│   │   ├── posts/presentation/
│   │   ├── communities/presentation/
│   │   ├── chat/presentation/
│   │   ├── profile/presentation/
│   │   ├── search/presentation/
│   │   ├── notifications/presentation/
│   │   └── settings/presentation/
│   └── shared/widgets/
│       ├── nadeem_logo.dart
│       └── nadeem_bottom_nav.dart
├── android/app/src/main/AndroidManifest.xml
├── scripts/generate_nadeem_sounds.py
└── test/widget_test.dart
