import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({super.key});

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  final String _orderNum =
      'FR${(DateTime.now().millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Align(
                alignment: Alignment.centerLeft, child: AppBackButton()),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    ScaleTransition(
                      scale: _scale,
                      child: Column(
                        children: [
                          const FoodRushLogo(size: 70, showText: true),
                          const SizedBox(height: 28),
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.success.withOpacity(0.25),
                                  blurRadius: 24,
                                  spreadRadius: 6,
                                )
                              ],
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              color: AppTheme.success,
                              size: 52,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Order Placed Successfully!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.textDark),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your order has been confirmed and\nis being prepared by the restaurant.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppTheme.textMuted,
                                height: 1.6),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.bgWhite,
                        borderRadius: AppTheme.radiusXl,
                        border: Border.all(color: AppTheme.divider),
                        boxShadow: AppTheme.cardShadow,
                      ),
                      child: Column(
                        children: [
                          _dRow('Order Number:', '#$_orderNum', hi: true),
                          const Divider(color: AppTheme.divider, height: 20),
                          _dRow('Estimated Time:', '30 - 45 minutes'),
                          const SizedBox(height: 10),
                          _dRow('Delivery To:', 'Gulberg III, Lahore'),
                          const SizedBox(height: 10),
                          _dRow('Payment:', 'Cash on Delivery'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // ⭐ FIXED BOTTOM BUTTONS (NO OVERFLOW)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: GoldButton(
                      label: 'Track My Order',
                      icon: const Icon(
                        Icons.location_searching_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onTap: () => Navigator.pushNamed(context, '/track-order'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context, '/home', (_) => false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppTheme.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: AppTheme.bgWhite,
                      ),
                      child: Text(
                        'Back to Home',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dRow(String l, String v, {bool hi = false}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark),
          ),
          Text(
            v,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: hi ? AppTheme.gold : AppTheme.textMed),
          ),
        ],
      );
}
