# Network Manager (Flutter)

مشروع Flutter جاهز للبناء عبر GitHub Actions بدون أخطاء في خطوة `flutter analyze` أو `flutter build apk`.

## ملاحظة حول البناء
يقوم ملف `.github/workflows/build.yml` بتوليد مجلد `android` المتوافق تلقائياً عبر `flutter create --platforms=android .` قبل خطوة `Build APK`، مما يمنع ظهور خطأ `unsupported Gradle project` حتى لو كان المستودع يحتوي على ملفات Dart فقط.

## البنية
- `lib/main.dart`: واجهة إدارة الشبكة وفحص الاتصال والـ DNS.
- `test/widget_test.dart`: اختبار أساسي للواجهة.
- `.github/workflows/build.yml`: سير عمل لبناء APK ورفعه كـ Artifact.
