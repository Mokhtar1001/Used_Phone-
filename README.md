# 📱 Used Phones Store (Merchnt)

تطبيق Flutter لمحل موبايلات مستعملة: عرض المنتجات، سلة وطلبات، بيع موبايلك بسعر تقديري، حجز معاينة في المحل، واكسسوارات (كابلات وباور بانك)، مع لوحة تحكم كاملة للأدمن. شغال على Android و iOS والويب، وبيدعم العربي والإنجليزي.

> **الحالة:** v1 قيد التجهيز للإطلاق. شوف قسم [الوضع الحالي](#-الوضع-الحالي-وحدود-v1) قبل ما تنشره.

---

## ✨ الميزات

### للعميل
- **تصفح الموبايلات:** فلترة بالقسم والسعر والحالة والرام، وبحث بالاسم أو الماركة.
- **نظام Grades:** كل موبايل له درجة (A / B / C) مع تفاصيل الحالة (الشاشة، الضهر، الجوانب...)، وصحة البطارية للآيفون.
- **الاكسسوارات:** سكشن مستقل تحت الموبايلات (كابلات + باور بانك) بمواصفات خاصة بكل نوع.
- **السلة والطلب:** أكواد خصم، عناوين توصيل محفوظة، والدفع عند الاستلام (مع عربون للمندوب خارج القاهرة).
- **بيع موبايلك:** اختيار الموديل والمساحة والإجابة على أسئلة الحالة، والتطبيق بيطلع سعر تقديري (min / max).
- **معاينة في المحل:** حجز ميعاد، والتليفون بيتحجز للعميل 24 ساعة.
- **حاجات تانية:** مفضلة، مقارنة بين 3 منتجات، تقييمات، نقاط ولاء بتتحول لكود خصم، مشاركة المنتج، وتسجيل دخول بجوجل.

### للأدمن
- لوحة تحكم وتحليلات (رسوم بيانية، عداد زيارات ومشاهدات).
- إضافة وتعديل المنتجات (موبايل / كابل / باور بانك) برفع صور.
- إدارة الطلبات، وطلبات المعاينة، وطلبات بيع الموبايلات.
- التحكم في أسعار "بيع موبايلك": الموديلات والمساحات والأسئلة والهامش.
- سجل المبيعات مع تصدير Excel.

---

## 🧱 التقنيات

| الجزء | التقنية |
|---|---|
| التطبيق | Flutter (Dart `>=3.3.0`) |
| الـ Backend | Supabase (Postgres، Auth، Storage، RPCs، Edge Functions) |
| إدارة الحالة | `provider` |
| الإشعارات | Firebase Cloud Messaging (للإشعارات بس) |
| الرسوم البيانية | `fl_chart` |
| تصدير Excel | `excel` |
| الترجمة | `flutter_localizations` + ملفات `.arb` (عربي / إنجليزي) |

---

## 📂 هيكل المشروع

```
lib/
├── main.dart                 # نقطة الدخول
├── core/                     # constants.dart (إعدادات Supabase ومواعيد المحل) + theme + responsive
├── themes/                   # app_theme.dart (الألوان والستايل)
├── models/                   # Product, Category, Profile, Chat, Order ...
├── services/                 # كل الاتصال بـ Supabase (منتجات، طلبات، شات، بيع، معاينة، ولاء...)
├── providers/                # إدارة الحالة (Auth, Product, Cart, Locale, Theme ...)
├── screens/
│   ├── auth/                 # تسجيل دخول، حساب جديد، نسيت كلمة السر
│   ├── customer/             # الرئيسية، تفاصيل المنتج، السلة، بيع موبايلك، المفضلة، المعاينة ...
│   └── admin/                # الداشبورد، المنتجات، الطلبات، التحليلات، سجل المبيعات ...
├── widgets/                  # مكونات قابلة لإعادة الاستخدام (كروت المنتجات، المحررات ...)
├── utils/                    # أدوات مساعدة
└── l10n/                     # app_ar.arb / app_en.arb

supabase/                     # ملفات الـ SQL (شوف قسم الـ Backend)
assets/                       # الصور والخطوط (Inter)
```

---

## 🚀 تشغيل المشروع

### المتطلبات
- Flutter SDK (يدعم Dart 3.3 أو أحدث): https://docs.flutter.dev/get-started/install
- مشروع على [Supabase](https://supabase.com)
- (اختياري) مشروع Firebase للإشعارات

### 1) تثبيت الحزم
```bash
flutter pub get
```

### 2) إعداد Supabase
1. أنشئ مشروع جديد على Supabase.
2. من **SQL Editor** شغّل ملفات الـ SQL الموجودة في فولدر `supabase/` (شوف [الـ Backend](#️-الـ-backend)).
3. من **Settings → API** هات `Project URL` و `anon public key`.
4. حطهم في `lib/core/constants.dart`:
   ```dart
   static const supabaseUrl = 'https://YOUR_PROJECT_ID.supabase.co';
   static const supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

> الـ `anon key` معمول إنه يبقى ظاهر في التطبيق، لكن ده معناه إن **أمان بياناتك كله بيعتمد على سياسات RLS** في Supabase. اتأكد منها قبل الإطلاق.

### 3) تحويل حسابك لأدمن
سجّل حساب جديد من التطبيق، وبعدين من Supabase → **Table Editor → `profiles`** غيّر عمود `role` من `customer` لـ `admin` في صفك. أول ما تدخل تاني هيفتحلك لوحة التحكم.

### 4) تسجيل الدخول بجوجل (اختياري)
- فعّل Google provider من Supabase → Authentication → Providers.
- ضيف الـ redirect التالي في **Authentication → URL Configuration → Redirect URLs**:
  ```
  io.supabase.merchnt://login-callback/
  ```
- الـ scheme متضاف بالفعل في `AndroidManifest.xml` و `Info.plist`. لو غيّرته، عدّل `oauthRedirectUrl` في `constants.dart` كمان.

### 5) الإشعارات (اختياري)
اتبع الخطوات في [`NOTIFICATIONS_SETUP.md`](NOTIFICATIONS_SETUP.md). من غير Firebase التطبيق هيشتغل عادي بس من غير إشعارات.
- Android: حط `google-services.json` في `android/app/`
- iOS: حط `GoogleService-Info.plist` في `ios/Runner/`

### 6) الترجمة والتشغيل
```bash
flutter gen-l10n
flutter run            # موبايل
flutter run -d chrome  # ويب
```

---

## 🎧 الاكسسوارات (كابلات + باور بانك)

الاكسسوار منتج عادي في جدول `products` بس له عمود `accessory_type` (`cable` أو `power_bank`). الموبايلات عمودها فاضي (`null`).

**التفعيل:** شغّل [`supabase/migration_accessories.sql`](supabase/migration_accessories.sql) مرة واحدة في SQL Editor. **لازم يتشغل قبل نشر التطبيق**، لأن الهوم بيفلتر بالعمود الجديد.

**إضافة اكسسوار:** من لوحة الأدمن → إضافة منتج → اختار (كابل / باور بانك) من الأزرار فوق.

| النوع | الحقول الخاصة |
|---|---|
| كابل | نوع الكابل (USB-C ↔ Lightning ...) والطول بالمتر |
| باور بانك | السعة (mAh) وقدرة الشحن (W) |

الاكسسوار مالوش Grade ولا مساحة ولا بطارية، ومش بيظهر له زرار "احجز معاينة".

> ⚠️ **المخزون:** كل منتج في النظام = قطعة واحدة (مفيش كمية). لو عندك أكتر من كابل من نفس النوع، ضيف كل واحد كمنتج منفصل لحد ما نضيف دعم الكمية.

---

## 🗄️ الـ Backend

### الجداول
`profiles` · `categories` · `products` · `product_images` · `favorites` · `reviews` · `orders` · `addresses` · `chats` · `messages` · `notifications` · `inspection_requests` · `sell_requests` · `sell_models` · `sell_model_storages` · `sell_questions` · `sell_question_options` · `sell_settings` · `loyalty_redemptions` · `site_visits`

### الدوال (RPCs)
| الدالة | الغرض |
|---|---|
| `place_cart_order` | إنشاء الطلب وحجز المنتجات من السيرفر |
| `validate_promo` | التحقق من كود الخصم |
| `redeem_loyalty_points` | تحويل نقاط الولاء لكود خصم |
| `book_store_visit` / `cancel_store_visit` | حجز وإلغاء المعاينة |
| `release_expired_holds` | فك حجز المنتجات اللي انتهت مدتها |
| `increment_product_views` / `log_visit` | عدادات المشاهدات والزيارات |

### Storage buckets
`product-images` · `chat-images` · `avatars`

### Edge Functions
- `send-chat-notification`: إرسال إشعارات الشات (بتحتاج `FIREBASE_SERVICE_ACCOUNT_JSON` كـ secret، شوف `NOTIFICATIONS_SETUP.md`).

### مواعيد المحل
مواعيد المعاينة بتتظبط من `lib/core/constants.dart`: `storeOpenHour`، `storeCloseHour`، `visitSlotMinutes`، `visitMaxDaysAhead`، `storeClosedWeekdays`، `holdHours`.
> `holdHours` لازم تتطابق مع الـ `interval '24 hours'` في ملف SQL بتاع المعاينة.

---

## 🧭 الوضع الحالي وحدود v1

**شغال:** كل الميزات المذكورة فوق.

**معطّل أو مخفي مؤقتًا في الكود الحالي:**
- الشات بين العميل والأدمن (التابات مخفية).
- الوضع الليلي واختيار اللغة (اللغة ثابتة إنجليزي حاليًا).
- تابات الإشعارات.

**معروف إنه ناقص:**
- الدفع الإلكتروني: المتاح دلوقتي دفع عند الاستلام بس. `checkout_screen.dart` (Stripe / Paymob) مش مستخدم في أي مكان، وهو بيستدعي Edge Function اسمها `create-payment` مش موجودة.
- مفيش اختبارات (tests) لحد دلوقتي.
- رفع صور الشات بيستخدم `dart:io`، فمش هيشتغل على الويب.
- مفيش كمية للمنتج (قطعة واحدة لكل منتج).

**قبل الإطلاق (Checklist):**
- [ ] إضافة الـ schema الأساسي (الجداول + RLS + الدوال) في فولدر `supabase/`. دلوقتي موجود في مشروع Supabase بس. صدّره بـ `supabase db dump` أو من لوحة التحكم.
- [ ] مراجعة سياسات RLS بحساب عميل عادي (ما يقدرش يعدّل `role`، ولا يشوف طلبات غيره، ولا يعدّل منتجات).
- [ ] تقييد مفاتيح Firebase من Google Cloud Console.
- [ ] تجربة طلب كامل على موبايل حقيقي بحساب عميل.
- [ ] إخفاء أو إكمال الشاشات المعطلة.
- [ ] حذف `checkout_screen.dart` لو مش هتستخدمه.

---

## 🤝 المساهمة

اعمل branch جديد لكل تعديل، وشغّل `flutter analyze` قبل الـ commit.

## 📄 الترخيص

حدد الترخيص اللي يناسبك (مثلًا MIT) وضيف ملف `LICENSE`.