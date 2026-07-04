import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';
import '../models/cart_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final items = globalCart.items;
    final subtotal = globalCart.totalPrice;
    const delivery = 99.0;
    final total = subtotal + delivery;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('My Cart (${globalCart.itemCount})',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        actions: [
          if (items.isNotEmpty)
            TextButton(
                onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                            title: Text('Clear Cart',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700)),
                            content: Text('Remove all items from cart?',
                                style: GoogleFonts.poppins()),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('Cancel',
                                      style: GoogleFonts.poppins())),
                              TextButton(
                                  onPressed: () {
                                    setState(() => globalCart.clear());
                                    Navigator.pop(context);
                                  },
                                  child: Text('Clear',
                                      style: GoogleFonts.poppins(
                                          color: AppTheme.danger,
                                          fontWeight: FontWeight.w700))),
                            ])),
                child: Text('Clear',
                    style: GoogleFonts.poppins(
                        color: AppTheme.danger, fontWeight: FontWeight.w600))),
        ],
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: AppTheme.divider, height: 1)),
      ),
      body: items.isEmpty
          ? _empty()
          : Column(children: [
              Expanded(
                  child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _cartItem(items[i]))),
              _summary(subtotal, delivery, total),
            ]),
      bottomNavigationBar: AppBottomNav(
          currentIndex: 2,
          onTap: (i) {
            if (i == 0)
              Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
            if (i == 1) Navigator.pushReplacementNamed(context, '/explore');
            if (i == 3) Navigator.pushNamed(context, '/profile');
          }),
    );
  }

  Widget _empty() => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: AppTheme.radiusXl,
                border: Border.all(color: AppTheme.gold.withOpacity(0.3))),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.shopping_cart_outlined,
                  size: 60, color: AppTheme.gold),
              const SizedBox(height: 12),
              Text('Your cart is empty',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.textDark)),
              const SizedBox(height: 4),
              Text('Add delicious food\nto get started!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                      color: AppTheme.textMuted, fontSize: 11)),
            ])),
        const SizedBox(height: 28),
        GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/explore'),
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
                decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: AppTheme.radiusFull,
                    boxShadow: AppTheme.goldShadow),
                child: Text('Explore Menu',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)))),
      ]));

  Widget _cartItem(CartItem ci) {
    final item = ci.foodItem;
    return Container(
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
            width: 68,
            height: 68,
            borderRadius: AppTheme.radiusMd),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(item.name,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark),
                    overflow: TextOverflow.ellipsis)),
            GestureDetector(
                onTap: () => setState(() => globalCart.removeItem(item.id)),
                child: const Icon(Icons.delete_outline_rounded,
                    color: AppTheme.danger, size: 20)),
          ]),
          Text('Rs. ${item.price.toInt()} each',
              style:
                  GoogleFonts.poppins(fontSize: 11, color: AppTheme.textMuted)),
          const SizedBox(height: 8),
          Row(children: [
            Container(
                decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.divider),
                    borderRadius: AppTheme.radiusSm),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  GestureDetector(
                      onTap: () =>
                          setState(() => globalCart.decreaseQuantity(item.id)),
                      child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                              color: AppTheme.bgInput,
                              borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(7))),
                          child: Icon(
                              ci.quantity == 1
                                  ? Icons.delete_outline
                                  : Icons.remove,
                              size: 16,
                              color: ci.quantity == 1
                                  ? AppTheme.danger
                                  : AppTheme.textDark))),
                  Container(
                      width: 34,
                      height: 30,
                      color: AppTheme.bgWhite,
                      child: Center(
                          child: Text('${ci.quantity}',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: AppTheme.textDark)))),
                  GestureDetector(
                      onTap: () =>
                          setState(() => globalCart.increaseQuantity(item.id)),
                      child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                              color: AppTheme.gold,
                              borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(7))),
                          child: const Icon(Icons.add,
                              size: 16, color: Colors.white))),
                ])),
            const Spacer(),
            Text('Rs. ${ci.totalPrice.toInt()}',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.gold)),
          ]),
        ])),
      ]),
    );
  }

  Widget _summary(double sub, double del, double total) => Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        decoration: BoxDecoration(
            color: AppTheme.bgWhite,
            border: const Border(top: BorderSide(color: AppTheme.divider)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4))
            ]),
        child: Column(children: [
          _row('Subtotal', 'Rs. ${sub.toInt()}'),
          const SizedBox(height: 8),
          _row('Delivery Fee', 'Rs. ${del.toInt()}'),
          const SizedBox(height: 12),
          const Divider(color: AppTheme.divider),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total Price',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark)),
            Text('Rs. ${total.toInt()}',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.gold)),
          ]),
          const SizedBox(height: 14),
          GoldButton(
              label: 'Checkout',
              onTap: () => Navigator.pushNamed(context, '/checkout')),
        ]),
      );

  Widget _row(String l, String v) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l,
            style:
                GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13)),
        Text(v,
            style: GoogleFonts.poppins(
                color: AppTheme.textDark,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ]);
}
