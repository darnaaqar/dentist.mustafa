import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/app_language.dart';
import '../../core/app_theme.dart';
import '../../data/auth_controller.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.auth, required this.language});

  final AuthController auth;
  final AppLanguage language;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _createAccount = false;
  bool _working = false;
  String? _error;
  String? _message;

  bool get isArabic => widget.language.isArabic;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _working = true;
      _error = null;
      _message = null;
    });
    try {
      if (_createAccount) {
        await widget.auth.createPatientAccount(
          displayName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await widget.auth.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _authMessage(error, isArabic));
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = isArabic
              ? 'تعذّر إكمال العملية. حاول مرة أخرى.'
              : 'We could not complete that. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(
        () => _error = isArabic
            ? 'أدخل بريدك الإلكتروني أولاً.'
            : 'Enter your email address first.',
      );
      return;
    }
    setState(() {
      _working = true;
      _error = null;
      _message = null;
    });
    try {
      await widget.auth.sendPasswordReset(email);
      if (mounted) {
        setState(
          () => _message = isArabic
              ? 'إذا كان البريد مسجلاً، ستصلك تعليمات إعادة تعيين كلمة المرور.'
              : 'If the email is registered, you will receive password reset instructions.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = isArabic
              ? 'تعذّر إرسال الطلب. تحقق من الإنترنت وحاول مجدداً.'
              : 'Could not send the request. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'الحساب' : 'Account')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              color: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.lock_person_outlined,
                        size: 38,
                        color: AppColors.turquoiseDark,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.auth.demoMode
                            ? (isArabic
                                  ? 'اختر طريقة المتابعة'
                                  : 'Choose how to continue')
                            : _createAccount
                            ? (isArabic
                                  ? 'إنشاء حساب مراجع'
                                  : 'Create patient account')
                            : (isArabic ? 'تسجيل الدخول' : 'Sign in'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.auth.demoMode
                            ? (isArabic
                                  ? 'تابع بصفتك مراجعاً أو ضمن فريق العيادة.'
                                  : 'Continue as a patient or clinic team member.')
                            : isArabic
                            ? 'يُستخدم الحساب لعرض مواعيدك فقط.'
                            : 'Your account is used to show your own appointments.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      if (widget.auth.demoMode) ...[
                        FilledButton.icon(
                          onPressed: () {
                            widget.auth.enterDemoPatient();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.person_outline),
                          label: Text(
                            isArabic ? 'متابعة كمراجع' : 'Continue as patient',
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () {
                            widget.auth.enterDemoDoctor();
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.medical_services_outlined),
                          label: Text(
                            isArabic
                                ? 'دخول طاقم العيادة'
                                : 'Clinic staff access',
                          ),
                        ),
                      ] else ...[
                        if (_createAccount) ...[
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: isArabic ? 'الاسم' : 'Name',
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                            validator: (value) =>
                                (value?.trim().length ?? 0) < 2
                                ? (isArabic
                                      ? 'أدخل اسماً من حرفين على الأقل.'
                                      : 'Enter at least two characters.')
                                : null,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          validator: (value) =>
                              value != null && value.contains('@')
                              ? null
                              : (isArabic
                                    ? 'أدخل بريداً إلكترونياً صحيحاً.'
                                    : 'Enter a valid email address.'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          autofillHints: _createAccount
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: isArabic ? 'كلمة المرور' : 'Password',
                            prefixIcon: const Icon(Icons.password_outlined),
                          ),
                          validator: (value) =>
                              (value?.length ?? 0) >= (_createAccount ? 8 : 1)
                              ? null
                              : (isArabic
                                    ? 'استخدم 8 أحرف على الأقل.'
                                    : 'Use at least 8 characters.'),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (_message != null) ...[
                          const SizedBox(height: 12),
                          Text(_message!, textAlign: TextAlign.center),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _working ? null : _submit,
                          child: _working
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(isArabic ? 'متابعة' : 'Continue'),
                        ),
                        if (!_createAccount)
                          TextButton(
                            onPressed: _working ? null : _resetPassword,
                            child: Text(
                              isArabic
                                  ? 'نسيت كلمة المرور؟'
                                  : 'Forgot password?',
                            ),
                          ),
                        TextButton(
                          onPressed: _working
                              ? null
                              : () => setState(() {
                                  _createAccount = !_createAccount;
                                  _error = null;
                                  _message = null;
                                }),
                          child: Text(
                            _createAccount
                                ? (isArabic
                                      ? 'لديك حساب؟ سجّل الدخول'
                                      : 'Already have an account? Sign in')
                                : (isArabic
                                      ? 'إنشاء حساب جديد'
                                      : 'Create a new account'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _authMessage(FirebaseAuthException error, bool isArabic) {
  return switch (error.code) {
    'email-already-in-use' =>
      isArabic
          ? 'هذا البريد مسجّل بالفعل. سجّل الدخول.'
          : 'This email is already registered. Sign in instead.',
    'invalid-credential' || 'user-not-found' || 'wrong-password' =>
      isArabic
          ? 'البريد أو كلمة المرور غير صحيحة.'
          : 'Email or password is incorrect.',
    'weak-password' =>
      isArabic ? 'اختر كلمة مرور أقوى.' : 'Choose a stronger password.',
    'operation-not-allowed' =>
      isArabic
          ? 'تسجيل البريد وكلمة المرور غير مفعّل في Firebase بعد.'
          : 'Email and password sign-in is not enabled in Firebase yet.',
    'network-request-failed' =>
      isArabic ? 'تحقق من اتصال الإنترنت.' : 'Check your internet connection.',
    _ =>
      isArabic
          ? 'تعذّر تسجيل الدخول. حاول مرة أخرى.'
          : 'Sign-in failed. Please try again.',
  };
}
