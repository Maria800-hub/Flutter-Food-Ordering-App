import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../main.dart';
import '../models/cart_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ExploreMenuScreen extends StatefulWidget {
  const ExploreMenuScreen({super.key});
  @override
  State<ExploreMenuScreen> createState() => _ExploreMenuScreenState();
}

class _ExploreMenuScreenState extends State<ExploreMenuScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _searchQ = '';
  final _searchCtrl = TextEditingController();
  final List<String> _cats = [
    'All',
    'Burgers',
    'Pizza',
    'Rice',
    'Starters',
    'Pasta',
    'Salads',
    'Desserts',
    'Drinks',
    'Wraps'
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _cats.length, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<FoodItem> get _filtered => sampleFoodItems.where((item) {
        final cat = _cats[_tabCtrl.index];
        return (cat == 'All' || item.category == cat) &&
            item.name.toLowerCase().contains(_searchQ.toLowerCase());
      }).toList();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        elevation: 0,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: const FoodRushLogo(size: 38, showText: true),
        centerTitle: true,
        actions: [
          Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/cart')
                      .then((_) => setState(() {})),
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Icon(Icons.shopping_cart_outlined,
                        size: 26, color: AppTheme.textDark),
                    if (globalCart.itemCount > 0)
                      Positioned(
                          top: -5,
                          right: -5,
                          child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                  color: Colors.red, shape: BoxShape.circle),
                              child: Center(
                                  child: Text('${globalCart.itemCount}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold))))),
                  ]))),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(98),
          child: Column(children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: Container(
                  decoration: BoxDecoration(
                      color: AppTheme.bgInput,
                      borderRadius: AppTheme.radiusMd,
                      border: Border.all(color: AppTheme.divider)),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _searchQ = v),
                    style: GoogleFonts.poppins(
                        color: AppTheme.textDark, fontSize: 14),
                    decoration: InputDecoration(
                        hintText: 'Search menu items...',
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: AppTheme.textMuted),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        filled: false,
                        suffixIcon: _searchQ.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear,
                                    color: AppTheme.textMuted),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchQ = '');
                                })
                            : null),
                  ),
                )),
            TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              labelColor: AppTheme.green,
              unselectedLabelColor: AppTheme.textMuted,
              indicatorColor: AppTheme.green,
              indicatorWeight: 2.5,
              labelStyle: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w500),
              tabs: _cats.map((c) => Tab(text: c)).toList(),
            ),
          ]),
        ),
      ),
      body: Column(children: [
        Container(
          margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: AppTheme.radiusMd,
              border: Border.all(color: AppTheme.gold.withOpacity(0.3))),
          child: Row(children: [
            Expanded(
                child: RichText(
                    text: TextSpan(children: [
              TextSpan(
                  text: 'Get 20% OFF ',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.green)),
              TextSpan(
                  text: 'Your First Order!',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark)),
            ]))),
            const ClipRRect(
                borderRadius: AppTheme.radiusSm,
                child: FoodImage(
                    url:
                        'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=100&q=60',
                    width: 56,
                    height: 46)),
          ]),
        ),
        Expanded(
          child: _filtered.isEmpty
              ? Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                      const Icon(Icons.no_meals_rounded,
                          size: 60, color: AppTheme.textMuted),
                      const SizedBox(height: 12),
                      Text('No items found',
                          style: GoogleFonts.poppins(
                              color: AppTheme.textMuted, fontSize: 16)),
                    ]))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 100),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: AppTheme.divider, height: 1),
                  itemBuilder: (ctx, i) {
                    final item = _filtered[i];
                    final inCart = globalCart.containsItem(item.id);
                    final isFav = auth.isFavorite(item.id);
                    return GestureDetector(
                      onTap: () => _showDetail(item),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(children: [
                            FoodImage(
                                url: item.imageUrl,
                                width: 78,
                                height: 78,
                                borderRadius: AppTheme.radiusMd),
                            const SizedBox(width: 14),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Row(children: [
                                    Expanded(
                                        child: Text(item.name,
                                            style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textDark))),
                                    if (!auth.isGuest)
                                      GestureDetector(
                                          onTap: () =>
                                              auth.toggleFavorite(item.id),
                                          child: Icon(
                                              isFav
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                      .favorite_border_rounded,
                                              color: isFav
                                                  ? Colors.red
                                                  : AppTheme.textMuted,
                                              size: 20)),
                                  ]),
                                  const SizedBox(height: 3),
                                  Text(item.description,
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppTheme.textMuted),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 5),
                                  Text('Rs. ${item.price.toInt()}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.gold)),
                                ])),
                            const SizedBox(width: 10),
                            GestureDetector(
                                onTap: () {
                                  setState(() => globalCart.addItem(item));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text('${item.name} added!',
                                              style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white)),
                                          backgroundColor: AppTheme.gold,
                                          duration:
                                              const Duration(milliseconds: 800),
                                          behavior: SnackBarBehavior.floating,
                                          shape: const RoundedRectangleBorder(
                                              borderRadius:
                                                  AppTheme.radiusMd)));
                                },
                                child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                        color: inCart
                                            ? AppTheme.success
                                            : AppTheme.gold,
                                        borderRadius: AppTheme.radiusMd,
                                        boxShadow: AppTheme.goldShadow),
                                    child: Icon(
                                        inCart
                                            ? Icons.check_rounded
                                            : Icons.add_rounded,
                                        color: Colors.white,
                                        size: 20))),
                          ])),
                    );
                  },
                ),
        ),
      ]),
      floatingActionButton: globalCart.itemCount > 0
          ? GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/cart')
                  .then((_) => setState(() {})),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      borderRadius: AppTheme.radiusFull,
                      boxShadow: [
                        BoxShadow(
                            color: AppTheme.gold.withOpacity(0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 6))
                      ]),
                  child: Text(
                      'Place Order  •  Rs. ${globalCart.totalPrice.toInt()}',
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14))))
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: AppBottomNav(
          currentIndex: 1,
          onTap: (i) {
            if (i == 0)
              Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
            if (i == 2)
              Navigator.pushNamed(context, '/cart')
                  .then((_) => setState(() {}));
            if (i == 3) Navigator.pushNamed(context, '/profile');
          }),
    );
  }

  void _showDetail(FoodItem item) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ItemDetailSheet(
          item: item, onAdd: () => setState(() => globalCart.addItem(item))));
}
