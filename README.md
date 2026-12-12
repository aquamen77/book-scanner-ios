# ماسح الكتب الذكي — مشروع iOS

مشروع SwiftUI يغلّف التطبيق داخل WKWebView، مع جسر حفظ الملفات
(PDF/JPG/TXT/Word) عبر منتقي مستندات iOS.

## البناء دون ماك (GitHub Actions)
1. أنشئ مستودعاً على GitHub وارفع محتويات هذا المجلد.
2. من تبويب Actions شغّل «Build unsigned IPA».
3. حمّل BookScanner-unsigned.ipa من Artifacts.

## التثبيت على الآيفون
- **مجاني:** AltStore أو SideStore بحساب Apple ID مجاني — التوقيع ينتهي
  بعد 7 أيام ويُجدَّد، وبحد أقصى 3 تطبيقات.
- **رسمي:** حساب Apple Developer ‏(99$/سنة) ثم TestFlight أو App Store.

## البناء بماك
ثبّت XcodeGen ثم `xcodegen generate` وافتح BookScanner.xcodeproj في Xcode.

الأيقونة: ولّدها بـ `python3 make_icon.py BookScanner/AppIcon.png` (تحتاج Pillow).
