import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/cart_model.dart';

// ── FoodRush Logo ──────────────────────────────────────────────────────────
class FoodRushLogo extends StatelessWidget {
  final double size;
  final bool showText;
  const FoodRushLogo({super.key, this.size = 80, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(width: size, height: size, child: CustomPaint(painter: _LogoPainter())),
      if (showText) ...[
        const SizedBox(height: 10),
        Row(mainAxisSize: MainAxisSize.min, children: [
          _line(), const SizedBox(width: 8),
          Text('FOOD RUSH',
              style: GoogleFonts.playfairDisplay(
                  fontSize: size * 0.26,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.gold,
                  letterSpacing: 2)),
          const SizedBox(width: 8), _line(),
        ]),
      ],
    ]);
  }

  Widget _line() => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 16, height: 1.5, color: AppTheme.gold),
        const SizedBox(height: 3),
        Container(width: 11, height: 1.5, color: AppTheme.gold),
        const SizedBox(height: 3),
        Container(width: 16, height: 1.5, color: AppTheme.gold),
      ]);
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final r = size.width * 0.37;
    final path = Path();
    path.addArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), 0.65, 2 * 3.14159 - 1.3);
    path.moveTo(cx - r * 0.55, cy + r * 0.65);
    path.quadraticBezierTo(cx, cy + r * 1.45, cx + r * 0.55, cy + r * 0.65);
    canvas.drawPath(path, p);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, size.height * 0.9), width: size.width * 0.32, height: size.height * 0.07),
        Paint()..color = AppTheme.gold.withOpacity(0.4)..style = PaintingStyle.fill);
    final up = Paint()
      ..color = AppTheme.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.048
      ..strokeCap = StrokeCap.round;
    final fx = cx - size.width * 0.09;
    final topY = cy - r * 0.6;
    final botY = cy + r * 0.48;
    canvas.drawLine(Offset(fx, topY + r * 0.42), Offset(fx, botY), up);
    canvas.drawLine(Offset(fx - size.width * 0.05, topY), Offset(fx - size.width * 0.05, topY + r * 0.36), up);
    canvas.drawLine(Offset(fx, topY), Offset(fx, topY + r * 0.38), up);
    canvas.drawLine(Offset(fx + size.width * 0.05, topY), Offset(fx + size.width * 0.05, topY + r * 0.36), up);
    canvas.drawLine(Offset(fx - size.width * 0.05, topY + r * 0.37), Offset(fx + size.width * 0.05, topY + r * 0.37), up);
    final kx = cx + size.width * 0.09;
    canvas.drawLine(Offset(kx, topY), Offset(kx, botY), up);
    final bp = Path()
      ..moveTo(kx, topY)
      ..lineTo(kx + size.width * 0.055, topY + r * 0.28)
      ..lineTo(kx, topY + r * 0.3);
    canvas.drawPath(bp, Paint()..color = AppTheme.gold..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Food Network Image ─────────────────────────────────────────────────────
class FoodImage extends StatelessWidget {
  final String url;
  final double? width, height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  const FoodImage({super.key, required this.url, this.width, this.height, this.fit = BoxFit.cover, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    Widget img = Image.network(url,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (ctx, child, prog) => prog == null
            ? child
            : Container(
                width: width,
                height: height,
                color: AppTheme.bgInput,
                child: const Center(child: CircularProgressIndicator(color: AppTheme.gold, strokeWidth: 2))),
        errorBuilder: (_, __, ___) => Container(
            width: width,
            height: height,
            color: AppTheme.bgInput,
            child: const Icon(Icons.restaurant, color: AppTheme.gold, size: 28)));
    return borderRadius != null ? ClipRRect(borderRadius: borderRadius!, child: img) : img;
  }
}

// ── Gold Button ────────────────────────────────────────────────────────────
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget? icon;
  final bool isLoading;
  const GoldButton({super.key, required this.label, required this.onTap, this.icon, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            borderRadius: AppTheme.radiusBtn,
            boxShadow: AppTheme.goldShadow),
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[icon!, const SizedBox(width: 10)],
                Text(label, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ]),
      ),
    );
  }
}

// ── Star Rating ────────────────────────────────────────────────────────────
class StarRating extends StatelessWidget {
  final double rating;
  final int reviews;
  final double size;
  const StarRating({super.key, required this.rating, required this.reviews, this.size = 13});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        ...List.generate(5, (i) {
          if (i < rating.floor()) return Icon(Icons.star_rounded, size: size, color: AppTheme.gold);
          if (i < rating) return Icon(Icons.star_half_rounded, size: size, color: AppTheme.gold);
          return Icon(Icons.star_outline_rounded, size: size, color: AppTheme.textMuted);
        }),
        const SizedBox(width: 4),
        Text('($reviews)', style: TextStyle(fontSize: size - 2, color: AppTheme.textMuted, fontFamily: 'Poppins')),
      ]);
}

// ── App Back Button ────────────────────────────────────────────────────────
class AppBackButton extends StatelessWidget {
  final bool dark;
  const AppBackButton({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: dark ? AppTheme.darkCard : AppTheme.bgWhite,
              borderRadius: AppTheme.radiusMd,
              border: Border.all(color: dark ? Colors.white12 : AppTheme.divider),
              boxShadow: dark ? [] : AppTheme.cardShadow),
          child: Icon(Icons.arrow_back_ios_new, size: 15, color: dark ? Colors.white : AppTheme.textDark),
        ),
      );
}

// ── Section Header ─────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  const SectionHeader({super.key, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
          if (onViewAll != null)
            GestureDetector(
                onTap: onViewAll,
                child: Row(children: [
                  Text('View All', style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.gold, fontWeight: FontWeight.w600)),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppTheme.gold),
                ])),
        ]),
      );
}

// ── Item Detail Bottom Sheet ───────────────────────────────────────────────
class ItemDetailSheet extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onAdd;
  const ItemDetailSheet({super.key, required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.96,
      minChildSize: 0.5,
      builder: (ctx, ctrl) => Container(
        decoration: const BoxDecoration(
            color: AppTheme.bgWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: SingleChildScrollView(
          controller: ctrl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: FoodImage(url: item.imageUrl, height: 260, width: double.infinity),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(item.name, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textDark))),
                  Text('Rs. ${item.price.toInt()}', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.gold)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  StarRating(rating: item.rating, reviews: item.reviews),
                  const SizedBox(width: 14),
                  const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text(item.prepTime, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                  const SizedBox(width: 14),
                  const Icon(Icons.local_fire_department_rounded, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text(item.calories, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
                ]),
                const SizedBox(height: 16),
                Text('Description', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                const SizedBox(height: 6),
                Text(item.description, style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textMuted, height: 1.6)),
                if (item.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Ingredients', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  const SizedBox(height: 10),
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: item.ingredients
                          .map((ing) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: AppTheme.bgInput,
                                  borderRadius: AppTheme.radiusFull,
                                  border: Border.all(color: AppTheme.divider)),
                              child: Text(ing, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMed))))
                          .toList()),
                ],
                const SizedBox(height: 24),
                GoldButton(
                    label: 'Add to Cart  •  Rs. ${item.price.toInt()}',
                    onTap: () { onAdd(); Navigator.pop(context); }),
                const SizedBox(height: 16),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Bottom Nav Bar (shared) ────────────────────────────────────────────────
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      );
}
