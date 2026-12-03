// ═════════════════════════════════════════════════════════════════════════
//  طبيبك — خدمة الدخول
//  • الدخول بحساب Google (Gmail) أو بالبريد الإلكتروني وكلمة المرور (Firebase Auth).
//  • الجلسة يحفظها Firebase على الجهاز تلقائياً ← يسجّل المستخدم مرة واحدة فقط كالواتساب.
//  • مفتاح المرور (Passkey) اختياري: يُربط عبر PasskeyService (انظر آخر الملف).
//
//  pubspec.yaml:
//    firebase_auth: ^5.0.0        (أو أي إصدار متوافق مع firebase_core عندك)
//    shared_preferences: ^2.2.0   (لحفظ الحساب على الجهاز وفتح التطبيق فوراً)
//
//  Firebase Console ← Authentication ← Sign-in method: فعّل «Email/Password» و«Google».
//  Android: أضف SHA-1 و SHA-256 للتطبيق في إعدادات المشروع حتى يعمل Google.
// ═════════════════════════════════════════════════════════════════════════
import 'package:firebase_auth/firebase_auth.dart';

/// خطأ دخول برسالة عربية جاهزة للعرض. الرسالة الفارغة = ألغى المستخدم العملية (لا تُعرض له).
class AuthFail implements Exception {
  const AuthFail(this.msg);
  final String msg;
  bool get cancelled => msg.isEmpty;
  @override
  String toString() => msg;
}

class AuthSvc {
  static FirebaseAuth get _a => FirebaseAuth.instance;

  static User? get user => _a.currentUser;
  static String get email => user?.email ?? '';
  static String get displayName => user?.displayName ?? '';

  /// الدخول (أو إنشاء الحساب) بحساب Google. يفتح نافذة اختيار الحساب.
  static Future<void> google() async {
    try {
      await _a.setLanguageCode('ar');
      await _a.signInWithProvider(GoogleAuthProvider());
    } on FirebaseAuthException catch (e) {
      throw AuthFail(_msg(e));
    }
  }

  /// حساب جديد بالبريد وكلمة المرور (ثم نرسل رسالة تأكيد البريد دون أن نمنع الدخول).
  static Future<void> signUp(String email, String pass) async {
    try {
      await _a.setLanguageCode('ar');
      final c = await _a.createUserWithEmailAndPassword(email: email, password: pass);
      try {
        await c.user?.sendEmailVerification();
      } catch (_) {}
    } on FirebaseAuthException catch (e) {
      throw AuthFail(_msg(e));
    }
  }

  static Future<void> signIn(String email, String pass) async {
    try {
      await _a.signInWithEmailAndPassword(email: email, password: pass);
    } on FirebaseAuthException catch (e) {
      throw AuthFail(_msg(e));
    }
  }

  /// يرسل رابط تغيير كلمة المرور إلى البريد.
  static Future<void> reset(String email) async {
    try {
      await _a.setLanguageCode('ar');
      await _a.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthFail(_msg(e));
    }
  }

  static Future<void> signOut() => _a.signOut();

  static String _msg(FirebaseAuthException e) {
    switch (e.code) {
      case 'web-context-canceled':
      case 'web-context-cancelled':
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
      case 'canceled':
      case 'cancelled':
        return ''; // ألغى المستخدم
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'البريد أو كلمة المرور غير صحيحة. وإن كنت سجّلت سابقاً بحساب Google فاستخدم زر Google.';
      case 'email-already-in-use':
        return 'هذا البريد مسجّل من قبل. اختر «لدي حساب» للدخول.';
      case 'account-exists-with-different-credential':
        return 'هذا البريد مرتبط بطريقة دخول أخرى. جرّب «المتابعة بحساب Google».';
      case 'weak-password':
        return 'كلمة المرور ضعيفة. استخدم 8 أحرف أو أرقام على الأقل.';
      case 'network-request-failed':
        return 'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.';
      case 'too-many-requests':
        return 'محاولات كثيرة. انتظر قليلاً ثم حاول مرة أخرى.';
      case 'user-disabled':
        return 'تم إيقاف هذا الحساب. تواصل مع الدعم.';
      case 'operation-not-allowed':
        return 'طريقة الدخول هذه غير مفعّلة في Firebase بعد.';
      default:
        return 'تعذّر إكمال العملية. حاول مرة أخرى.';
    }
  }
}

// ───────────────────────── مفتاح المرور (اختياري) ─────────────────────────
/// واجهة مفتاح المرور. التطبيق لا يعتمد عليه للدخول: هو قفل/حماية إضافية يختارها المستخدم.
/// اربط هنا خدمتك الحالية (PasskeyAuthService) بتنفيذ هذه الدوال الأربع، ثم عيّن في main():
///     kPasskey = MyPasskeyService();
/// وطالما kPasskey = null فلن تظهر أي شاشة أو خيار لمفتاح المرور.
abstract class PasskeyService {
  /// هل يدعم الجهاز مفاتيح المرور؟
  Future<bool> isAvailable();

  /// ينشئ مفتاح مرور ويربطه بالحساب الحالي. true عند النجاح.
  Future<bool> enroll();

  /// يطلب بصمة/وجه/قفل الجهاز ويتحقق من المفتاح. true عند النجاح.
  Future<bool> verify();

  /// يحذف مفتاح المرور من هذا الحساب.
  Future<void> remove();
}

PasskeyService? kPasskey;
