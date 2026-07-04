import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text.trim(),
        rememberMe: _rememberMe);
    if (ok && mounted)
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkRadial),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const AppBackButton(dark: true),
                    const SizedBox(height: 32),
                    Text('Welcome Back!',
                        style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('Login to continue ordering your favourite food',
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppTheme.darkMuted)),
                    const SizedBox(height: 32),
                    if (auth.error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: AppTheme.danger.withOpacity(0.15),
                            borderRadius: AppTheme.radiusMd,
                            border: Border.all(
                                color: AppTheme.danger.withOpacity(0.4))),
                        child: Row(children: [
                          const Icon(Icons.error_outline,
                              color: AppTheme.danger, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(auth.error!,
                                  style: GoogleFonts.poppins(
                                      color: AppTheme.danger, fontSize: 13))),
                          GestureDetector(
                              onTap: () => auth.clearError(),
                              child: const Icon(Icons.close,
                                  color: AppTheme.danger, size: 18)),
                        ]),
                      ),
                    _label('Email Address'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: _darkDec(
                          'Enter your email', Icons.mail_outline_rounded),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Enter a valid email'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _label('Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      style: const TextStyle(color: Colors.white),
                      decoration: _darkDec(
                              'Enter your password', Icons.lock_outline_rounded)
                          .copyWith(
                        suffixIcon: IconButton(
                            icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppTheme.darkMuted),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure)),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Min 6 characters'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    _label('Phone Number'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white),
                      decoration:
                          _darkDec('+92 XXX XXXXXXX', Icons.phone_outlined),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Enter phone number'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (v) =>
                                  setState(() => _rememberMe = v ?? false),
                              activeColor: AppTheme.gold,
                              side: const BorderSide(color: Colors.white30),
                            ),
                            Text('Remember me',
                                style: GoogleFonts.poppins(
                                    color: Colors.white70, fontSize: 13)),
                          ]),
                          TextButton(
                              onPressed: () => _showForgotPassword(),
                              child: Text('Forgot Password?',
                                  style: GoogleFonts.poppins(
                                      color: AppTheme.goldLight,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13))),
                        ]),
                    const SizedBox(height: 8),
                    GoldButton(
                        label: 'Login', onTap: _login, isLoading: auth.loading),
                    const SizedBox(height: 24),
                    Row(children: [
                      const Expanded(child: Divider(color: Colors.white12)),
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('OR',
                              style: GoogleFonts.poppins(
                                  color: AppTheme.darkMuted, fontSize: 13))),
                      const Expanded(child: Divider(color: Colors.white12)),
                    ]),
                    const SizedBox(height: 24),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text("Don't have an account? ",
                          style: GoogleFonts.poppins(
                              color: AppTheme.darkMuted, fontSize: 14)),
                      GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/signup'),
                          child: Text('Sign Up',
                              style: GoogleFonts.poppins(
                                  color: AppTheme.goldLight,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14))),
                    ]),
                    const SizedBox(height: 32),
                  ]),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _darkDec(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        fillColor: AppTheme.darkCard,
        filled: true,
        border: const OutlineInputBorder(
            borderRadius: AppTheme.radiusMd, borderSide: BorderSide.none),
        enabledBorder: const OutlineInputBorder(
            borderRadius: AppTheme.radiusMd,
            borderSide: BorderSide(color: Colors.white12)),
        focusedBorder: const OutlineInputBorder(
            borderRadius: AppTheme.radiusMd,
            borderSide: BorderSide(color: AppTheme.gold, width: 1.5)),
        hintStyle: const TextStyle(color: AppTheme.darkMuted, fontSize: 14),
        prefixIconColor: AppTheme.darkMuted,
      );

  Widget _label(String t) => Text(t,
      style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white));

  void _showForgotPassword() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppTheme.bgWhite,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reset Password',
                        style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark)),
                    const SizedBox(height: 8),
                    Text('Enter your email to receive a reset link.',
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppTheme.textMuted)),
                    const SizedBox(height: 16),
                    TextField(
                        controller: ctrl,
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: AppTheme.textDark),
                        decoration: const InputDecoration(
                            hintText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined))),
                    const SizedBox(height: 16),
                    GoldButton(
                        label: 'Send Reset Email',
                        onTap: () async {
                          final auth = context.read<AuthProvider>();
                          final ok = await auth.resetPassword(ctrl.text.trim());
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(ok
                                  ? 'Reset email sent! Check your inbox.'
                                  : auth.error ?? 'Error'),
                              backgroundColor:
                                  ok ? AppTheme.success : AppTheme.danger));
                        }),
                  ]),
            ));
  }
}
