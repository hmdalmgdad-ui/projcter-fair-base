import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/auth_error_messages.dart';
import '../../data/services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _key = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _login = true, _busy = false, _hidePassword = true;

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final auth = context.read<AuthService>();
      if (_login) {
        await auth.signIn(_email.text, _password.text);
      } else {
        await auth.register(_email.text, _password.text);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(authErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Card(
                        child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Form(
                                key: _key,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                          width: 76,
                                          height: 76,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                              color: colors.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(24)),
                                          child: Icon(Icons.task_alt_rounded,
                                              size: 42, color: colors.primary)),
                                      const SizedBox(height: 20),
                                      Text(
                                          _login
                                              ? 'مرحبًا بعودتك'
                                              : 'أنشئ حسابك',
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 7),
                                      Text(
                                          _login
                                              ? 'سجّل الدخول لمتابعة مهامك'
                                              : 'ابدأ بتنظيم مهامك اليومية',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              color: colors.onSurfaceVariant)),
                                      const SizedBox(height: 24),
                                      TextFormField(
                                          controller: _email,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (v) =>
                                              v == null || v.trim().isEmpty
                                                  ? 'البريد مطلوب'
                                                  : (!v.contains('@') ||
                                                          !v.contains('.')
                                                      ? 'أدخل بريدًا صحيحًا'
                                                      : null),
                                          decoration: const InputDecoration(
                                              labelText: 'البريد الإلكتروني',
                                              prefixIcon:
                                                  Icon(Icons.email_outlined))),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                          controller: _password,
                                          obscureText: _hidePassword,
                                          validator: (v) => v == null ||
                                                  v.isEmpty
                                              ? 'كلمة المرور مطلوبة'
                                              : (v.length < 6
                                                  ? 'استخدم 6 أحرف على الأقل'
                                                  : null),
                                          decoration: InputDecoration(
                                              labelText: 'كلمة المرور',
                                              prefixIcon: const Icon(
                                                  Icons.lock_outline),
                                              suffixIcon: IconButton(
                                                  onPressed: () => setState(
                                                      () => _hidePassword =
                                                          !_hidePassword),
                                                  icon: Icon(_hidePassword
                                                      ? Icons
                                                          .visibility_outlined
                                                      : Icons
                                                          .visibility_off_outlined)))),
                                      const SizedBox(height: 22),
                                      FilledButton(
                                          onPressed: _busy ? null : _submit,
                                          style: FilledButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 15)),
                                          child: _busy
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2))
                                              : Text(_login
                                                  ? 'تسجيل الدخول'
                                                  : 'إنشاء الحساب')),
                                      TextButton(
                                          onPressed: _busy
                                              ? null
                                              : () => setState(
                                                  () => _login = !_login),
                                          child: Text(_login
                                              ? 'ليس لديك حساب؟ أنشئ حسابًا'
                                              : 'لديك حساب؟ تسجيل الدخول')),
                                    ]))))),
              ),
            ),
          ),
        ));
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }
}
