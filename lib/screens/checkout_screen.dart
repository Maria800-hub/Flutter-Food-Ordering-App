import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addrCtrl =
      TextEditingController(text: 'House 45, Block B, Gulberg III, Lahore');

  int _selPay = 0;
  bool _loading = false;

  final _payments = [
    {
      'label': 'Cash on Delivery',
      'sub': 'Pay when order arrives',
      'icon': Icons.money_rounded
    },
    {
      'label': 'EasyPaisa',
      'sub': 'Mobile wallet payment',
      'icon': Icons.phone_android_rounded
    },
    {
      'label': 'JazzCash',
      'sub': 'Mobile wallet payment',
      'icon': Icons.account_balance_wallet_rounded
    },
    {
      'label': 'Credit / Debit Card',
      'sub': 'Visa, Mastercard',
      'icon': Icons.credit_card_rounded
    },
  ];

  double get sub => globalCart.totalPrice;
  double get del => 99;
  double get total => sub + del;

  @override
  void dispose() {
    _addrCtrl.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (_addrCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter delivery address'),
          backgroundColor: Colors.red));
      return;
    }

    setState(() => _loading = true);

    final auth = context.read<AuthProvider>();

    try {
      if (!auth.isGuest && auth.user != null) {
        await FirebaseService.placeOrder(
          userId: auth.user!.uid,
          cartItems: globalCart.items.toList(),
          deliveryAddress: _addrCtrl.text,
          paymentMethod: (_payments[_selPay]['label'] as String),
          deliveryFee: del,
        );
      }

      globalCart.clear();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, '/order-confirmation', (r) => r.settings.name == '/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppBackButton(),
        ),
        title: Text(
          'Checkout',
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800, color: AppTheme.textDark),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: AppTheme.divider, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: FoodRushLogo(size: 54, showText: true)),
            const SizedBox(height: 22),

            _secTitle('📍 Delivery Address'),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.bgWhite,
                borderRadius: AppTheme.radiusLg,
                border: Border.all(color: AppTheme.divider),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_rounded,
                      color: AppTheme.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _addrCtrl.text,
                      style: GoogleFonts.poppins(
                          color: AppTheme.textDark, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: _addrCtrl,
              maxLines: 2,
              style:
                  GoogleFonts.poppins(color: AppTheme.textDark, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Edit delivery address...',
                prefixIcon: Icon(Icons.edit_location_alt_outlined),
              ),
            ),

            // ⭐ NEW OPTIONAL MAP BUTTON (ADDED ONLY)
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.map_outlined, color: AppTheme.gold, size: 18),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () async {
                    final result =
                        await Navigator.pushNamed(context, '/map-picker');
                    if (result != null) {
                      setState(() {
                        _addrCtrl.text = result.toString();
                      });
                    }
                  },
                  child: Text(
                    "Select from Map",
                    style: GoogleFonts.poppins(
                      color: AppTheme.gold,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            _secTitle('Payment Method'),
            const SizedBox(height: 10),

            ...List.generate(_payments.length, (i) {
              final p = _payments[i];
              final sel = i == _selPay;

              return GestureDetector(
                onTap: () => setState(() => _selPay = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFFFF8E1) : AppTheme.bgWhite,
                    borderRadius: AppTheme.radiusMd,
                    border: Border.all(
                        color: sel ? AppTheme.gold : AppTheme.divider,
                        width: sel ? 1.5 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.gold : AppTheme.bgInput,
                          borderRadius: AppTheme.radiusMd,
                        ),
                        child: Icon(
                          p['icon'] as IconData,
                          color: sel ? Colors.white : AppTheme.textMuted,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['label'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      sel ? AppTheme.gold : AppTheme.textDark),
                            ),
                            Text(
                              p['sub'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        sel ? Icons.check_circle : Icons.circle_outlined,
                        color: sel ? AppTheme.gold : AppTheme.textMuted,
                      )
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 22),

            _secTitle('Bill Summary'),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgWhite,
                borderRadius: AppTheme.radiusLg,
                border: Border.all(color: AppTheme.divider),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  _bRow('Item Total', 'Rs. ${sub.toInt()}'),
                  const SizedBox(height: 8),
                  _bRow('Delivery Fee', 'Rs. ${del.toInt()}'),
                  const SizedBox(height: 8),
                  _bRow('Discount', 'Rs. 0'),
                  const Divider(color: AppTheme.divider),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Payable',
                          style:
                              GoogleFonts.poppins(fontWeight: FontWeight.w800)),
                      Text('Rs. ${total.toInt()}',
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.gold)),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 26),

            GoldButton(
              label: 'Place Order  •  Rs. ${total.toInt()}',
              icon: const Icon(Icons.credit_card_rounded, color: Colors.white),
              onTap: _place,
              isLoading: _loading,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _secTitle(String t) => Text(
        t,
        style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark),
      );

  Widget _bRow(String l, String v) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l,
              style:
                  GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 13)),
          Text(v,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      );
}
