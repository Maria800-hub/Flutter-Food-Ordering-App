import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class RateOrderScreen extends StatefulWidget {
  final String orderId;
  const RateOrderScreen({super.key, required this.orderId});
  @override
  State<RateOrderScreen> createState() => _RateOrderScreenState();
}

class _RateOrderScreenState extends State<RateOrderScreen> {
  double _rating = 0;
  final _reviewCtrl = TextEditingController();
  bool _loading = false;

  final List<String> _quickTags = [
    'Delicious!',
    'Fast Delivery',
    'Great Packaging',
    'Hot & Fresh',
    'Will Order Again'
  ];
  final Set<String> _selectedTags = {};

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      final reviewText = [
        if (_selectedTags.isNotEmpty) _selectedTags.join(', '),
        if (_reviewCtrl.text.isNotEmpty) _reviewCtrl.text,
      ].join('. ');
      await FirebaseService.rateOrder(
          orderId: widget.orderId, rating: _rating, review: reviewText);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Thank you for your feedback! 🎉'),
            backgroundColor: AppTheme.success));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'), backgroundColor: AppTheme.danger));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('Rate Your Order',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          // Order ID
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: AppTheme.radiusFull,
                  border: Border.all(color: AppTheme.gold.withOpacity(0.3))),
              child: Text('Order #${widget.orderId}',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.gold,
                      fontSize: 13))),
          const SizedBox(height: 28),

          // Food illustration
          const Text('🍽️', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text('How was your order?',
              style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark)),
          const SizedBox(height: 6),
          Text('Your feedback helps us improve',
              style:
                  GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted)),
          const SizedBox(height: 32),

          // Star Rating
          Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return GestureDetector(
                  onTap: () => setState(() => _rating = star.toDouble()),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      _rating >= star
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: _rating >= star ? 52 : 44,
                      color:
                          _rating >= star ? AppTheme.gold : AppTheme.textMuted,
                    ),
                  ),
                );
              })),
          const SizedBox(height: 12),
          if (_rating > 0)
            Text(_ratingLabel(_rating),
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.gold)),
          const SizedBox(height: 28),

          // Quick tags
          Align(
              alignment: Alignment.centerLeft,
              child: Text('Quick feedback',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.textDark))),
          const SizedBox(height: 10),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickTags.map((tag) {
                final sel = _selectedTags.contains(tag);
                return GestureDetector(
                  onTap: () => setState(() =>
                      sel ? _selectedTags.remove(tag) : _selectedTags.add(tag)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                        color: sel ? AppTheme.gold : AppTheme.bgWhite,
                        borderRadius: AppTheme.radiusFull,
                        border: Border.all(
                            color: sel ? AppTheme.gold : AppTheme.divider)),
                    child: Text(tag,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppTheme.textMed)),
                  ),
                );
              }).toList()),
          const SizedBox(height: 24),

          // Written review
          Align(
              alignment: Alignment.centerLeft,
              child: Text('Write a review (optional)',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.textDark))),
          const SizedBox(height: 10),
          TextField(
            controller: _reviewCtrl,
            maxLines: 4,
            maxLength: 250,
            style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textDark),
            decoration: const InputDecoration(
              hintText: 'Tell us more about your experience...',
              alignLabelWithHint: true,
              filled: true,
              fillColor: AppTheme.bgWhite,
              border: OutlineInputBorder(
                  borderRadius: AppTheme.radiusMd,
                  borderSide: BorderSide(color: AppTheme.divider)),
            ),
          ),
          const SizedBox(height: 28),

          GoldButton(
              label: 'Submit Review', onTap: _submit, isLoading: _loading),
          const SizedBox(height: 12),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Skip for now',
                  style: GoogleFonts.poppins(
                      color: AppTheme.textMuted, fontSize: 13))),
        ]),
      ),
    );
  }

  String _ratingLabel(double r) {
    if (r >= 5) return 'Excellent! 🤩';
    if (r >= 4) return 'Very Good! 😊';
    if (r >= 3) return 'Good 🙂';
    if (r >= 2) return 'Fair 😐';
    return 'Poor 😞';
  }
}
