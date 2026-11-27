[![flutterdesignpatterns.com deployment](https://github.com/mkobuolys/flutter-design-patterns/actions/workflows/main.yml/badge.svg)](https://github.com/mkobuolys/flutter-design-patterns/actions/workflows/main.yml)

# أنماط التصميم في Flutter — النسخة المصرية

تطبيق مفتوح المصدر بيشرح [أنماط التصميم في البرمجة الكائنية](https://en.wikipedia.org/wiki/Design_Patterns) بـ Dart و Flutter. النسخة دي مترجمة للعربية المصرية، بكلام بسيط وودود، مع ديزاين جديد واتجاه RTL.

المشروع الأصلي: https://flutterdesignpatterns.com/

التطبيق ده هو الجزء العملي من [سلسلة مقالات Flutter Design Patterns](https://kazlauskas.dev/blog/flutter-design-patterns-0-introduction) للمؤلف Mangirdas Kazlauskas — واحنا احتفظنا بحقه في المشروع الأصلي.

<p float="left">
	<img src="./images/home.png" alt="الصفحة الرئيسية" width="250">
	<img src="./images/creational.png" alt="الأنماط الإنشائية" width="250">
	<img src="./images/structural.png" alt="الأنماط الهيكلية" width="250">
	<img src="./images/behavioral.png" alt="الأنماط السلوكية" width="250">
    <img src="./images/markdown.png" alt="شرح الأنماط" width="250">
	<img src="./images/flyweight.png" alt="مثال نمط الوزن الخفيف" width="250">
	<img src="./images/command.png" alt="مثال نمط الأمر" width="250">
	<img src="./images/iterator.png" alt="مثال نمط المكرر" width="250">
	<img src="./images/prototype.png" alt="مثال نمط النساخ" width="250">
</p>

## إزاي تشغّله؟

لو أول مرة تستخدم Flutter، ابدأ بدليل [تثبيت Flutter](https://flutter.dev/setup/).

بعدين شغّل الأوامر دي:

```
git clone https://github.com/Mo7amed-fawzy/flutter-design-patterns.git
cd flutter-design-patterns
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

أمر `flutter run` بيبني التطبيق وينصّبه على جهازك أو المحاكي.
