import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'البريد أو كلمة المرور غير صحيحة.';
      case 'email-already-in-use':
        return 'هذا البريد مسجل مسبقًا.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة؛ استخدم 6 أحرف على الأقل.';
      case 'too-many-requests':
        return 'محاولات كثيرة، انتظر قليلًا ثم حاول.';
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت.';
      case 'operation-not-allowed':
        return 'فعّل تسجيل الدخول بالبريد وكلمة المرور من إعدادات Firebase Authentication.';
      case 'user-disabled':
        return 'تم إيقاف هذا الحساب. تواصل مع مسؤول التطبيق.';
      case 'requires-recent-login':
        return 'سجّل الدخول مجددًا ثم أعد المحاولة.';
      case 'internal-error':
        return 'حدث خطأ مؤقت في خدمة المصادقة. حاول مجددًا.';
      default:
        return error.message ?? 'حدث خطأ في المصادقة.';
    }
  }
  return 'حدث خطأ غير متوقع.';
}
