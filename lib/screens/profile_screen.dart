import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('Profile',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        actions: [
          if (!auth.isGuest)
            IconButton(
                icon: const Icon(Icons.settings_outlined,
                    color: AppTheme.textDark),
                onPressed: () => Navigator.pushNamed(context, '/settings')),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // Avatar header
          Container(
              color: AppTheme.bgWhite,
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Stack(children: [
                  CircleAvatar(
                      radius: 48,
                      backgroundColor: const Color(0xFFFFF8E1),
                      backgroundImage: user?.photoUrl != null
                          ? NetworkImage(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? const Icon(Icons.person_rounded,
                              size: 52, color: AppTheme.gold)
                          : null),
                  if (!auth.isGuest)
                    Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                            onTap: () {},
                            child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                    color: AppTheme.gold,
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 16)))),
                ]),
                const SizedBox(height: 14),
                Text(auth.displayName,
                    style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark)),
                if (!auth.isGuest) ...[
                  const SizedBox(height: 4),
                  Text(auth.userEmail,
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppTheme.textMuted)),
                  if (user?.phone.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(user!.phone,
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppTheme.textMuted)),
                  ],
                ],
                if (auth.isGuest) ...[
                  const SizedBox(height: 16),
                  GoldButton(
                      label: 'Login / Sign Up',
                      onTap: () => Navigator.pushNamed(context, '/login')),
                ],
              ])),
          const SizedBox(height: 12),

          // Menu Items
          _section(context, 'Account', [
            if (!auth.isGuest)
              _tile(
                  context, Icons.receipt_long_outlined, 'My Orders', '/orders'),
            _tile(context, Icons.favorite_outline_rounded, 'Favourites',
                '/favorites'),
            if (!auth.isGuest)
              _tile(context, Icons.location_on_outlined, 'Delivery Addresses',
                  '/addresses'),
            if (!auth.isGuest)
              _tile(context, Icons.credit_card_outlined, 'Payment Methods',
                  '/payment'),
          ]),
          _section(context, 'Preferences', [
            _tile(context, Icons.settings_outlined, 'Settings', '/settings'),
            _tile(context, Icons.help_outline_rounded, 'Help & Support', null,
                onTap: () => _showHelp(context)),
            _tile(context, Icons.info_outline_rounded, 'About FoodRush', null,
                onTap: () => _showAbout(context)),
          ]),
          if (!auth.isGuest)
            Padding(
                padding: const EdgeInsets.all(20),
                child: OutlinedButton(
                    onPressed: () => _confirmLogout(context, auth),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                        minimumSize: const Size(double.infinity, 50),
                        shape: const RoundedRectangleBorder(
                            borderRadius: AppTheme.radiusBtn)),
                    child: Text('Logout',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.danger)))),
          const SizedBox(height: 20),
          Text('FoodRush v1.0.0',
              style:
                  GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> tiles) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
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
        const SizedBox(height: 4),
      ]);

  Widget _tile(BuildContext context, IconData icon, String label, String? route,
      {VoidCallback? onTap}) {
    const isLast = false;
    return ListTile(
      leading: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
              color: Color(0xFFFFF8E1), borderRadius: AppTheme.radiusSm),
          child: Icon(icon, color: AppTheme.gold, size: 20)),
      title: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          size: 14, color: AppTheme.textMuted),
      onTap: onTap ??
          (route != null ? () => Navigator.pushNamed(context, route) : null),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
                title: Text('Logout',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                content: Text('Are you sure you want to logout?',
                    style: GoogleFonts.poppins()),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: GoogleFonts.poppins())),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.danger),
                      onPressed: () async {
                        await auth.logout();
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/', (_) => false);
                      },
                      child: Text('Logout',
                          style: GoogleFonts.poppins(color: Colors.white))),
                ]));
  }

  void _showHelp(BuildContext context) => showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgWhite,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Help & Support',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 16),
            ListTile(
                leading: const Icon(Icons.email_outlined, color: AppTheme.gold),
                title: Text('Email Us', style: GoogleFonts.poppins()),
                subtitle: const Text('support@foodrush.pk')),
            ListTile(
                leading: const Icon(Icons.phone_outlined, color: AppTheme.gold),
                title: Text('Call Us', style: GoogleFonts.poppins()),
                subtitle: const Text('+92 300 1234567')),
            const SizedBox(height: 16),
          ])));

  void _showAbout(BuildContext context) => showAboutDialog(
      context: context,
      applicationName: 'FoodRush',
      applicationVersion: '1.0.0',
      applicationIcon: const FoodRushLogo(size: 40, showText: false));
}
