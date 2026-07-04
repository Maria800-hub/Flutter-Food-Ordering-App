import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/encryption_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  List<Map<String, dynamic>> _cards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final cards = await EncryptionService.loadCards();
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('Payment Methods',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : Column(children: [
              Expanded(
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Saved Cards
                          if (_cards.isNotEmpty) ...[
                            Text('Saved Cards',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppTheme.textMuted)),
                            const SizedBox(height: 10),
                            ..._cards.map((card) => _cardTile(card)),
                            const SizedBox(height: 20),
                          ],
                          // Wallets
                          Text('Mobile Wallets',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppTheme.textMuted)),
                          const SizedBox(height: 10),
                          _walletTile('EasyPaisa', Icons.phone_android_rounded,
                              Colors.green),
                          _walletTile('JazzCash',
                              Icons.account_balance_wallet_rounded, Colors.red),
                          const SizedBox(height: 20),
                          Text('Other Methods',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppTheme.textMuted)),
                          const SizedBox(height: 10),
                          _walletTile('Cash on Delivery', Icons.money_rounded,
                              AppTheme.gold),
                        ],
                      ))),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: GoldButton(
                      label: 'Add New Card',
                      icon: const Icon(Icons.add_card_rounded,
                          color: Colors.white),
                      onTap: () => _showAddCard())),
            ]),
    );
  }

  Widget _cardTile(Map<String, dynamic> card) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
          gradient: AppTheme.goldGradient, borderRadius: AppTheme.radiusLg),
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(card['brand'] ?? 'Card',
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
          const SizedBox(height: 6),
          Text('**** **** **** ${card['last4']}',
              style: GoogleFonts.poppins(
                  color: Colors.white70, fontSize: 14, letterSpacing: 2)),
          const SizedBox(height: 4),
          Text(card['holderName'] ?? '',
              style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12)),
        ]),
        const Spacer(),
        GestureDetector(
            onTap: () async {
              await EncryptionService.deleteCard(card['id']);
              _loadCards();
            },
            child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.white24, borderRadius: AppTheme.radiusMd),
                child: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white, size: 20))),
      ]));

  Widget _walletTile(String name, IconData icon, Color color) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: AppTheme.bgWhite,
          borderRadius: AppTheme.radiusMd,
          border: Border.all(color: AppTheme.divider),
          boxShadow: AppTheme.cardShadow),
      child: ListTile(
        leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: AppTheme.radiusMd),
            child: Icon(icon, color: color, size: 22)),
        title: Text(name,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textDark)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppTheme.textMuted),
      ));

  void _showAddCard() {
    final numCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();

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
                  Text('Add New Card',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 16),
                  TextField(
                      controller: numCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(16)
                      ],
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppTheme.textDark),
                      decoration: const InputDecoration(
                          hintText: 'Card Number',
                          prefixIcon: Icon(Icons.credit_card_rounded))),
                  const SizedBox(height: 12),
                  TextField(
                      controller: nameCtrl,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppTheme.textDark),
                      decoration: const InputDecoration(
                          hintText: 'Cardholder Name',
                          prefixIcon: Icon(Icons.person_outline_rounded))),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: TextField(
                            controller: expiryCtrl,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: AppTheme.textDark),
                            decoration: const InputDecoration(
                                hintText: 'MM/YY',
                                prefixIcon: Icon(Icons.date_range_rounded)))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: TextField(
                            controller: cvvCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4)
                            ],
                            obscureText: true,
                            style: GoogleFonts.poppins(
                                fontSize: 14, color: AppTheme.textDark),
                            decoration: const InputDecoration(
                                hintText: 'CVV',
                                prefixIcon: Icon(Icons.lock_outline_rounded)))),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                      'Your card details are encrypted and stored securely on this device.',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 16),
                  GoldButton(
                      label: 'Save Card',
                      onTap: () async {
                        if (numCtrl.text.length < 16 ||
                            nameCtrl.text.isEmpty ||
                            expiryCtrl.text.isEmpty) return;
                        await EncryptionService.saveCard({
                          'number': numCtrl.text,
                          'holderName': nameCtrl.text,
                          'expiry': expiryCtrl.text
                        });
                        Navigator.pop(ctx);
                        _loadCards();
                      }),
                ])));
  }
}
