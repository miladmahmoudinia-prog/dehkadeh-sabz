# Unity Client — دهکده سبز

این پوشه اکنون یک اسکلت مستقل Unity 6 برای ساخت نمونه اولیه سه‌بعدی دهکده است. اپ Flutter قبلی در شاخه اصلی حفظ شده و جایگزین نشده است.

## وضعیت فعلی

- فایل نسخه Unity و Package Manifest اضافه شده‌اند.
- مولد محیط اولیه سه‌بعدی، خانه روستایی، انبار، کرت‌های آزمایشی، درخت و آبراه را در زمان اجرا می‌سازد.
- حیوانات نمونه داخل صحنه Greybox با ساختار سلسله‌مراتبی و حرکت Idle ساده اجرا می‌شوند.
- Pipeline مدل‌سازی، فایل‌های گاو و مرغ را در Blender ریگ می‌کند و خروجی GLB و FBX همراه با کلیپ‌های Cow_Idle / Cow_Walk / Cow_Eat و Chicken_Idle / Chicken_Walk / Chicken_Peck / Chicken_WingFlap می‌سازد.
- Workflow ساخت Unity همین FBXها را داخل پروژه تولید می‌کند؛ `AnimalAssetPipeline` آن‌ها را به Prefab و Animator Controller تبدیل می‌کند و محیط دهکده در صورت وجود Prefab از مدل ریگ‌شده استفاده می‌کند.
- در بازی می‌توان از `FarmAnimalController.Walk()`, `Eat()` و `Idle()` برای تغییر حالت حیوان استفاده کرد. اسکریپت `FarmAnimalMotion` فقط fallback ساده Greybox است.
- کنترل دوربین ایزومتریک با کشیدن صفحه و pinch zoom وجود دارد.
- اسکریپت Editor صحنه نمونه را تولید و APK اندروید را می‌سازد.
- Workflow جداگانه GitHub Actions برای ساخت APK اضافه شده است.

**محدودیت مهم:** مدل‌های فعلی از Primitiveهای خود Unity ساخته می‌شوند و فقط Greybox قابل مشاهده‌اند؛ هنوز دارایی هنری نهایی، انیمیشن حیوانات، اقتصاد کامل، UI نهایی یا بک‌اند آنلاین وجود ندارد. این کدها هنوز در Unity Editor واقعی کامپایل و روی گوشی تست نشده‌اند.

## باز کردن پروژه

در Unity Hub نسخه 6000.0.0f1 را نصب و پوشه unity-client را باز کنید. برای ورودی لمسی/ماوس، Active Input Handling باید روی Input Manager یا Both باشد.

## ساخت APK از GitHub

Workflow با نام **Build Unity Android APK** روی push به شاخه بازسازی اجرا می‌شود یا می‌توان آن را از Actions به‌صورت دستی اجرا کرد. برای فعال شدن build ابری، مالک مخزن باید لایسنس Unity را به‌صورت Repository Secret با نام UNITY_LICENSE اضافه کند. فایل لایسنس را در کد یا مخزن commit نکنید.

خروجی موفق در بخش Artifacts همان اجرای Workflow با نام dehkadeh-sabz-unity-android-apk قابل دریافت است. تا زمانی که Workflow واقعاً سبز نشده، APK را آماده یا تست‌شده تلقی نکنید.

## قواعد فنی

- هیچ ارز، موجودی یا نتیجه معامله‌ای در کلاینت authoritative نیست.
- منطق بازی از UI و رندر جدا نگه داشته شود.
- تنظیمات قابل بالانس در ScriptableObject یا داده نسخه‌دار قرار گیرند.
- فایل‌های حجیم هنری با Git LFS یا Addressables مدیریت شوند.
