# SHADOW FRONT — Godot 4 Mobile Prototype

**نوع اللعبة:** 3D / Third-person / Story-driven military action  
**المحرك:** Godot 4.3+  
**المنصة المستهدفة:** Android (مع إمكانية التصدير إلى Windows وLinux)

## القصة
في عالم خيالي مزقته الحرب، يتلقى الجندي "آدم" أمراً باستعادة جهاز معلومات من بلدة مهجورة. عليه تأمين المنطقة، جمع الجهاز، ثم الوصول إلى نقطة الإخلاء. هذا الفصل نموذج أولي قابل للتوسعة، وليس تصويراً لحادثة تاريخية حقيقية.

## الموجود في النسخة الحالية
- ساحة قتال ثلاثية الأبعاد مولدة برمجياً.
- لاعب بمنظور الشخص الثالث وكاميرا متابعة.
- حركة WASD على الكمبيوتر وعصا لمس افتراضية على الهاتف.
- إطلاق نار وإعادة تعبئة.
- خصوم يلاحقون اللاعب ويهاجمونه عند الاقتراب.
- صحة وذخيرة وهدف جمع المعلومات ونقطة إخلاء.
- واجهة عربية أولية.

## التشغيل على الكمبيوتر
1. نزّل Godot 4.3 أو أحدث من https://godotengine.org/
2. فك ضغط المشروع.
3. افتح Godot Project Manager واختر **Import**.
4. اختر ملف `project.godot` داخل مجلد `ShadowFront`.
5. اضغط Run (F6/F5).

التحكم:
- الحركة: WASD أو الأسهم.
- إطلاق النار: زر الفأرة الأيسر أو Space (يمكن ربطه من إعدادات Input).
- إعادة التلقيم: R.

## تصدير Android
1. ثبّت Android Studio وAndroid SDK.
2. من Godot افتح **Editor > Manage Export Templates** وثبّت قوالب التصدير المطابقة لإصدار Godot.
3. افتح **Project > Export** ثم أضف Android preset.
4. عيّن حزمة التطبيق مثل `com.example.shadowfront`.
5. صدّر APK للتجربة أو AAB للنشر على Google Play.

> قد تحتاج إعداد مسارات Android SDK/JDK من Editor Settings. لا يحتوي المشروع على توقيع إصدار Release؛ أنشئ keystore خاصاً بك قبل النشر.

## رفعه إلى GitHub
أنشئ Repository جديداً باسم `shadow-front` ثم من داخل مجلد المشروع نفّذ:

```bash
git init
git add .
git commit -m "Initial SHADOW FRONT mobile game prototype"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/shadow-front.git
git push -u origin main
```

## ملاحظات التطوير
هذه نسخة Prototype أولية تستخدم أشكالاً ثلاثية الأبعاد بسيطة بدلاً من نماذج وأصوات تجارية. الخطوات التالية المقترحة: إضافة نماذج شخصيات وبيئة عالية الجودة، أنيميشن، مؤثرات صوتية، نظام حفظ، مراحل قصة إضافية، وتحسين واجهة اللمس للأجهزة المختلفة.
