import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifOrders = true;
  bool _notifOffers = true;
  bool _notifUpdates = false;
  bool _saveLocation = true;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('Settings',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
      ),
      body: SingleChildScrollView(
          child: Column(children: [
        // ── Appearance ──────────────────────────────────────────────────
        _section('Appearance', [
          _switchTile(
            icon: Icons.dark_mode_rounded,
            iconColor: const Color(0xFF5C6BC0),
            title: 'Dark Mode',
            subtitle: 'Switch to dark theme',
            value: themeProvider.isDark,
            onChanged: (_) => themeProvider.toggleTheme(),
          ),
          _arrowTile(
            icon: Icons.language_rounded,
            iconColor: AppTheme.gold,
            title: 'Language',
            subtitle: _language,
            onTap: () => _showLanguagePicker(),
          ),
        ]),

        // ── Notifications ───────────────────────────────────────────────
        _section('Notifications', [
          _switchTile(
            icon: Icons.receipt_long_outlined,
            iconColor: AppTheme.success,
            title: 'Order Updates',
            subtitle: 'Get notified about your order status',
            value: _notifOrders,
            onChanged: (v) => setState(() => _notifOrders = v),
          ),
          _switchTile(
            icon: Icons.local_offer_outlined,
            iconColor: AppTheme.gold,
            title: 'Offers & Promotions',
            subtitle: 'Receive deals and discount alerts',
            value: _notifOffers,
            onChanged: (v) => setState(() => _notifOffers = v),
          ),
          _switchTile(
            icon: Icons.campaign_outlined,
            iconColor: Colors.blue,
            title: 'App Updates',
            subtitle: 'News and feature announcements',
            value: _notifUpdates,
            onChanged: (v) => setState(() => _notifUpdates = v),
          ),
        ]),

        // ── Privacy ─────────────────────────────────────────────────────
        _section('Privacy & Location', [
          _switchTile(
            icon: Icons.location_on_outlined,
            iconColor: AppTheme.danger,
            title: 'Save Location',
            subtitle: 'Remember your delivery locations',
            value: _saveLocation,
            onChanged: (v) => setState(() => _saveLocation = v),
          ),
          _arrowTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: Colors.indigo,
            title: 'Privacy Policy',
            onTap: () {},
          ),
          _arrowTile(
            icon: Icons.description_outlined,
            iconColor: Colors.teal,
            title: 'Terms & Conditions',
            onTap: () {},
          ),
        ]),

        // ── Account ─────────────────────────────────────────────────────
        if (!auth.isGuest)
          _section('Account', [
            _arrowTile(
              icon: Icons.lock_outline_rounded,
              iconColor: AppTheme.gold,
              title: 'Change Password',
              onTap: () => _showChangePassword(context, auth),
            ),
            _arrowTile(
              icon: Icons.delete_outline_rounded,
              iconColor: AppTheme.danger,
              title: 'Delete Account',
              titleColor: AppTheme.danger,
              onTap: () => _confirmDeleteAccount(context, auth),
            ),
          ]),

        const SizedBox(height: 32),
        Text('FoodRush v1.0.0  •  Made with ❤️ in Pakistan',
            style:
                GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
        const SizedBox(height: 24),
      ])),
    );
  }

  Widget _section(String title, List<Widget> tiles) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted))),
        Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
                color: AppTheme.bgWhite,
                borderRadius: AppTheme.radiusLg,
                border: Border.all(color: AppTheme.divider)),
            child: Column(children: tiles)),
      ]);

  Widget _switchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      ListTile(
        leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: AppTheme.radiusSm),
            child: Icon(icon, color: iconColor, size: 20)),
        title: Text(title,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: GoogleFonts.poppins(
                    fontSize: 11, color: AppTheme.textMuted))
            : null,
        trailing: Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.gold),
      );

  Widget _arrowTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) =>
      ListTile(
        leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: AppTheme.radiusSm),
            child: Icon(icon, color: iconColor, size: 20)),
        title: Text(title,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: titleColor ?? AppTheme.textDark)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w600))
            : null,
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppTheme.textMuted),
        onTap: onTap,
      );

  void _showLanguagePicker() {
    final langs = ['English', 'اردو (Urdu)', 'پنجابی (Punjabi)'];
    showModalBottomSheet(
        context: context,
        backgroundColor: AppTheme.bgWhite,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 12),
              Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: AppTheme.radiusFull)),
              const SizedBox(height: 14),
              Text('Select Language',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
              const SizedBox(height: 8),
              ...langs.map((lang) => ListTile(
                  title: Text(lang,
                      style: GoogleFonts.poppins(color: AppTheme.textDark)),
                  trailing: _language == lang
                      ? const Icon(Icons.check_circle, color: AppTheme.gold)
                      : null,
                  onTap: () {
                    setState(() => _language = lang);
                    Navigator.pop(context);
                  })),
              const SizedBox(height: 12),
            ]));
  }

  void _showChangePassword(BuildContext context, AuthProvider auth) {
    final emailCtrl = TextEditingController(text: auth.userEmail);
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
                  Text('We\'ll send a reset link to your email.',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppTheme.textMuted)),
                  const SizedBox(height: 16),
                  TextField(
                      controller: emailCtrl,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppTheme.textDark),
                      decoration: const InputDecoration(
                          hintText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 16),
                  GoldButton(
                      label: 'Send Reset Email',
                      onTap: () async {
                        final success =
                            await auth.resetPassword(emailCtrl.text);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(success
                                ? 'Reset email sent! Check your inbox.'
                                : auth.error ?? 'Error'),
                            backgroundColor:
                                success ? AppTheme.success : AppTheme.danger));
                      }),
                ])));
  }

  void _confirmDeleteAccount(BuildContext context, AuthProvider auth) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
                title: Text('Delete Account',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, color: AppTheme.danger)),
                content: Text(
                    'This will permanently delete your account and all data. This cannot be undone.',
                    style: GoogleFonts.poppins(fontSize: 13)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: GoogleFonts.poppins())),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.danger),
                      onPressed: () async {
                        Navigator.pop(context);
                        await auth.logout();
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/', (_) => false);
                      },
                      child: Text('Delete',
                          style: GoogleFonts.poppins(color: Colors.white))),
                ]));
  }
}
