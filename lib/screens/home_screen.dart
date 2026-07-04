import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/ad_provider.dart';
import '../main.dart';
import '../models/cart_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/admin_timer_ad.dart';
import '../screens/admin/admin_orders_screen.dart';
import '../screens/admin/admin_ad_control.dart';
import '../screens/map_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  String _location = 'Gulberg, Lahore';
  String _selectedAddress = '';

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return AdminTimerAd(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        body: SafeArea(
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(child: _topBar()),
            SliverToBoxAdapter(child: _searchBar()),
            SliverToBoxAdapter(child: _promoBanner()),
            if (auth.isAdmin && !auth.isGuest)
              SliverToBoxAdapter(
                child: _adminPanelCard(),
              ),
            SliverToBoxAdapter(
                child: SectionHeader(
                    title: '🍽️  Popular Food',
                    onViewAll: () => Navigator.pushNamed(context, '/explore')
                        .then((_) => _refresh()))),
            SliverToBoxAdapter(child: _popularScroll()),
            SliverToBoxAdapter(
                child: SectionHeader(
                    title: '🏆  Best Sellers',
                    onViewAll: () => Navigator.pushNamed(context, '/explore')
                        .then((_) => _refresh()))),
            SliverToBoxAdapter(child: _bestSellers()),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ]),
        ),
        bottomNavigationBar:
            AppBottomNav(currentIndex: _navIndex, onTap: _onNavTap),
      ),
    );
  }

  void _onNavTap(int i) {
    setState(() => _navIndex = i);
    if (i == 1)
      Navigator.pushNamed(context, '/explore')
          .then((_) => setState(() => _navIndex = 0));
    if (i == 2)
      Navigator.pushNamed(context, '/orders')
          .then((_) => setState(() => _navIndex = 0));
    if (i == 3)
      Navigator.pushNamed(context, '/profile')
          .then((_) => setState(() => _navIndex = 0));
  }

  // ─── TOP BAR WITH LOCATION PICKER ──────────────────────────────────
  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Row(children: [
          GestureDetector(
            onTap: _showLocationPicker,
            child: Row(children: [
              const Icon(Icons.location_on_rounded,
                  color: AppTheme.gold, size: 20),
              const SizedBox(width: 6),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Delivery Location',
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: AppTheme.textMuted)),
                Row(children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      _selectedAddress.isNotEmpty
                          ? _selectedAddress
                          : _location,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down,
                      size: 18, color: AppTheme.textDark),
                ]),
              ]),
            ]),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () =>
                Navigator.pushNamed(context, '/cart').then((_) => _refresh()),
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                      color: AppTheme.bgWhite,
                      borderRadius: AppTheme.radiusMd,
                      border: Border.all(color: AppTheme.divider),
                      boxShadow: AppTheme.cardShadow),
                  child: const Icon(Icons.shopping_cart_outlined,
                      color: AppTheme.textDark, size: 22)),
              if (globalCart.itemCount > 0)
                Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                            color: Colors.red, shape: BoxShape.circle),
                        child: Center(
                            child: Text('${globalCart.itemCount}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold))))),
            ]),
          ),
        ]),
      );

  // ─── LOCATION PICKER WITH MAP ──────────────────────────────────────
  void _showLocationPicker() {
    final locs = [
      'Gulberg, Lahore',
      'DHA Phase 5, Lahore',
      'Johar Town, Lahore',
      'Model Town, Lahore',
      'Bahria Town, Lahore',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgWhite,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: AppTheme.radiusFull,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Select Delivery Location',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Choose from saved locations or pick from map',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ MAP PICKER BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () async {
                    Navigator.pop(context);
                    final result =
                        await Navigator.pushNamed(context, '/map-picker');
                    if (result != null && result is String) {
                      setState(() {
                        _selectedAddress = result;
                        _location = result;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: AppTheme.radiusMd,
                      border: Border.all(
                        color: AppTheme.gold.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.gold.withOpacity(0.12),
                            borderRadius: AppTheme.radiusMd,
                          ),
                          child: const Icon(
                            Icons.map_outlined,
                            color: AppTheme.gold,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pick from Map',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              Text(
                                'Select location using Google Maps',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppTheme.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),

              // Saved Locations
              ...locs.map((loc) => ListTile(
                    leading:
                        const Icon(Icons.location_on, color: AppTheme.gold),
                    title: Text(
                      loc,
                      style: GoogleFonts.poppins(
                        color: AppTheme.textDark,
                        fontSize: 13,
                      ),
                    ),
                    trailing: _location == loc || _selectedAddress == loc
                        ? const Icon(Icons.check_circle, color: AppTheme.gold)
                        : null,
                    onTap: () {
                      setState(() {
                        _location = loc;
                        _selectedAddress = loc;
                      });
                      Navigator.pop(context);
                    },
                  )),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }

  // ─── SEARCH BAR ─────────────────────────────────────────────────────
  Widget _searchBar() => GestureDetector(
        onTap: () =>
            Navigator.pushNamed(context, '/explore').then((_) => _refresh()),
        child: Container(
          margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
              color: AppTheme.bgWhite,
              borderRadius: AppTheme.radiusLg,
              border: Border.all(color: AppTheme.divider),
              boxShadow: AppTheme.cardShadow),
          child: Row(children: [
            const Icon(Icons.search_rounded,
                color: AppTheme.textMuted, size: 20),
            const SizedBox(width: 10),
            Text('Search for food...',
                style: GoogleFonts.poppins(
                    color: AppTheme.textMuted, fontSize: 14)),
          ]),
        ),
      );

  // ─── PROMO BANNER ──────────────────────────────────────────────────
  Widget _promoBanner() => Container(
        margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        height: 130,
        decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: AppTheme.radiusXl,
            border: Border.all(color: AppTheme.gold.withOpacity(0.3))),
        child: ClipRRect(
          borderRadius: AppTheme.radiusXl,
          child: Stack(children: [
            Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: FoodImage(
                    url:
                        'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=300&q=70',
                    width: 130,
                    height: 130,
                    fit: BoxFit.cover,
                    borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(20)))),
            Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                          text: TextSpan(children: [
                        TextSpan(
                            text: 'Get 20% OFF ',
                            style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.green)),
                        TextSpan(
                            text: 'Your First Order!',
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textDark)),
                      ])),
                      const SizedBox(height: 10),
                      GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/explore')
                              .then((_) => _refresh()),
                          child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                  color: AppTheme.gold,
                                  borderRadius: AppTheme.radiusFull),
                              child: Text('Order Now',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)))),
                    ])),
          ]),
        ),
      );

  // ─── POPULAR FOOD SCROLL ───────────────────────────────────────────
  Widget _popularScroll() => SizedBox(
        height: 210,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: popularItems.length,
          itemBuilder: (ctx, i) {
            final item = popularItems[i];
            return GestureDetector(
              onTap: () => _showDetail(item),
              child: Container(
                width: 148,
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                    color: AppTheme.bgWhite,
                    borderRadius: AppTheme.radiusLg,
                    border: Border.all(color: AppTheme.divider),
                    boxShadow: AppTheme.cardShadow),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(children: [
                        FoodImage(
                            url: item.imageUrl,
                            height: 108,
                            width: double.infinity,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16))),
                        Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                                onTap: () {
                                  setState(() => globalCart.addItem(item));
                                  _snack(item.name);
                                },
                                child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                        color: AppTheme.gold,
                                        borderRadius: AppTheme.radiusSm),
                                    child: const Icon(Icons.add,
                                        color: Colors.white, size: 18)))),
                      ]),
                      Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textDark),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 3),
                                Text('Rs. ${item.price.toInt()}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.gold)),
                                const SizedBox(height: 3),
                                StarRating(
                                    rating: item.rating,
                                    reviews: item.reviews,
                                    size: 11),
                              ])),
                    ]),
              ),
            );
          },
        ),
      );

  // ─── BEST SELLERS ──────────────────────────────────────────────────
  Widget _bestSellers() => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: bestSellerItems.length,
        itemBuilder: (ctx, i) {
          final item = bestSellerItems[i];
          return GestureDetector(
            onTap: () => _showDetail(item),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppTheme.bgWhite,
                  borderRadius: AppTheme.radiusLg,
                  border: Border.all(color: AppTheme.divider),
                  boxShadow: AppTheme.cardShadow),
              child: Row(children: [
                FoodImage(
                    url: item.imageUrl,
                    width: 78,
                    height: 78,
                    borderRadius: AppTheme.radiusMd),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(item.name,
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark)),
                      const SizedBox(height: 3),
                      Text(item.description,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppTheme.textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      Text('Rs. ${item.price.toInt()}',
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.gold)),
                    ])),
                const SizedBox(width: 10),
                GestureDetector(
                    onTap: () {
                      setState(() => globalCart.addItem(item));
                      _snack(item.name);
                    },
                    child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: AppTheme.gold,
                            borderRadius: AppTheme.radiusMd,
                            boxShadow: AppTheme.goldShadow),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 20))),
              ]),
            ),
          );
        },
      );

  // ─── ITEM DETAIL SHEET ─────────────────────────────────────────────
  void _showDetail(FoodItem item) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ItemDetailSheet(
          item: item, onAdd: () => setState(() => globalCart.addItem(item))));

  void _snack(String name) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('$name added to cart!',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, color: Colors.white)),
          backgroundColor: AppTheme.gold,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMd)));

  // ─── ADMIN PANEL CARD ──────────────────────────────────────────────
  Widget _adminPanelCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "🛠️ Admin Panel",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Manage orders, ads, and delivery status",
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          const SizedBox(height: 12),

          // 🔥 TWO BUTTONS - ORDERS & ADS
          Row(
            children: [
              // 👉 ORDERS BUTTON
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.admin_panel_settings, size: 18),
                  label: const Text("Orders"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminOrdersScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // 👉 ADS BUTTON
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.ads_click, size: 18),
                  label: const Text("Ads"),
                  onPressed: () {
                    Navigator.pushNamed(context, '/admin-ads');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
