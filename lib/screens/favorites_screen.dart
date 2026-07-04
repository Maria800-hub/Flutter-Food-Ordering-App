import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/cart_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../main.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favIds = auth.user?.favoriteIds ?? [];
    final favItems =
        sampleFoodItems.where((f) => favIds.contains(f.id)).toList();

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('Favourites',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
      ),
      body: auth.isGuest
          ? _guestMsg(context)
          : favItems.isEmpty
              ? _emptyMsg()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favItems.length,
                  itemBuilder: (ctx, i) {
                    final item = favItems[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                          color: AppTheme.bgWhite,
                          borderRadius: AppTheme.radiusLg,
                          border: Border.all(color: AppTheme.divider),
                          boxShadow: AppTheme.cardShadow),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: FoodImage(
                            url: item.imageUrl,
                            width: 66,
                            height: 66,
                            borderRadius: AppTheme.radiusMd),
                        title: Text(item.name,
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppTheme.textDark)),
                        subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.description,
                                  style: GoogleFonts.poppins(
                                      fontSize: 11, color: AppTheme.textMuted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text('Rs. ${item.price.toInt()}',
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: AppTheme.gold)),
                            ]),
                        trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                  onTap: () => auth.toggleFavorite(item.id),
                                  child: const Icon(Icons.favorite_rounded,
                                      color: Colors.red, size: 22)),
                              GestureDetector(
                                  onTap: () {
                                    globalCart.addItem(item);
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                            content:
                                                Text('${item.name} added!'),
                                            backgroundColor: AppTheme.gold,
                                            behavior: SnackBarBehavior.floating,
                                            duration:
                                                const Duration(seconds: 1)));
                                  },
                                  child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                          color: AppTheme.gold,
                                          borderRadius: AppTheme.radiusSm),
                                      child: const Icon(Icons.add,
                                          color: Colors.white, size: 18))),
                            ]),
                      ),
                    );
                  }),
    );
  }

  Widget _emptyMsg() => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.favorite_border_rounded,
            size: 72, color: AppTheme.textMuted),
        const SizedBox(height: 14),
        Text('No favourites yet',
            style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark)),
        const SizedBox(height: 6),
        Text('Tap ♡ on any food item to save it here',
            style:
                GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
      ]));

  Widget _guestMsg(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.lock_outline_rounded,
                size: 72, color: AppTheme.textMuted),
            const SizedBox(height: 14),
            Text('Login to save favourites',
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            const SizedBox(height: 8),
            Text('Sign in to keep track of your favourite food.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppTheme.textMuted)),
            const SizedBox(height: 24),
            GoldButton(
                label: 'Login / Sign Up',
                onTap: () => Navigator.pushNamed(context, '/login')),
          ])));
}
