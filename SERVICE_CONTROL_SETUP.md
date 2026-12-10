# التحكم المركزي في الخدمات

تقرأ نسخة تطبيق المستخدم إعدادات الوثيقة `appSettings/services` مباشرة من Firestore.

أنشئ الوثيقة يدوياً من Firebase Console:
- Firestore Database
- Start collection: `appSettings`
- Document ID: `services`

مثال للحقول:

```json
{
  "doctorBooking": true,
  "beds": true,
  "bedICU": true,
  "bedHDU": true,
  "bedCCU": true,
  "bedRegular": true,
  "homeServices": true,
  "homeDoctor": true,
  "homeNursing": true,
  "homeLab": true,
  "ambulance": true,
  "bedsMessage": "حجز الأسرّة متوقف مؤقتاً. يرجى المحاولة لاحقاً.",
  "homeServicesMessage": "الخدمات المنزلية متوقفة حالياً. يرجى المحاولة لاحقاً."
}
```

- `true`: الخدمة مفعّلة.
- `false`: الخدمة متوقفة.
- عند إيقاف الخدمة، يستطيع التطبيق إظهار رسالة التوقف المحددة.
- إذا كان الحقل أو الوثيقة غير موجود، يعتبر التطبيق الخدمة مفعّلة للمحافظة على توافق النسخ القديمة.
- مفاتيح `bedICU`, `bedHDU`, `bedCCU`, `bedRegular` تمنع إنشاء حجوزات النوع المتوقف من خلال Firestore Rules.
- قواعد Firestore تسمح للمستخدمين المسجلين بقراءة الوثيقة فقط، ولا تسمح لأي تطبيق عميل بتعديلها. عدّلها من Firebase Console أو Admin SDK بصلاحية موثوقة فقط.

مهم:
- هذا إعداد مركزي للمنصة، وليس إعداد توفر الخدمة في مركز بعينه.
- إيقاف `ambulance` حالياً يخفي مدخل الإسعاف في الشاشة الرئيسية فقط؛ لم يتم ربط مسار حجز الإسعاف في هذا التغيير بحارس Firestore، لذلك لا تستخدمه كإيقاف أمني نهائي قبل مراجعة مسار الإسعاف.
- بعد نشر القواعد وبناء نسخة تطبيق المستخدم الجديدة، ستصل تغييرات الإعدادات مباشرة دون إصدار تحديث جديد لكل تغيير لاحق.
