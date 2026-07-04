import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TrackOrderScreen extends StatefulWidget {
  const TrackOrderScreen({super.key});
  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen>
    with TickerProviderStateMixin {
  final int _step = 1;
  late AnimationController _pulse;
  late Animation<double> _pa;

  final _steps = [
    {
      'title': 'Order Confirmed',
      'desc': 'Your order has been received',
      'icon': Icons.check_circle_rounded,
      'time': '2:30 PM'
    },
    {
      'title': 'Preparing Order',
      'desc': 'Restaurant is preparing your food',
      'icon': Icons.restaurant_rounded,
      'time': '2:35 PM'
    },
    {
      'title': 'Out for Delivery',
      'desc': 'Rider is on the way to you',
      'icon': Icons.delivery_dining_rounded,
      'time': 'Exp. 3:05 PM'
    },
    {
      'title': 'Delivered',
      'desc': 'Enjoy your meal! 😊',
      'icon': Icons.home_rounded,
      'time': 'Exp. 3:15 PM'
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pa = Tween<double>(begin: 0.85, end: 1.15)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        elevation: 0,
        leading: Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/home', (_) => false),
                child: const AppBackButton())),
        title: Text('Track Order',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: AppTheme.divider, height: 1)),
      ),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            // Map Placeholder
            Container(
                height: 170,
                decoration: BoxDecoration(
                    borderRadius: AppTheme.radiusXl,
                    border: Border.all(color: AppTheme.divider),
                    boxShadow: AppTheme.cardShadow),
                child: ClipRRect(
                    borderRadius: AppTheme.radiusXl,
                    child: Stack(children: [
                      const Positioned.fill(
                          child: FoodImage(
                              url:
                                  'https://images.unsplash.com/photo-1508193638397-1c4234db14d8?w=600&q=60',
                              height: 170,
                              width: double.infinity,
                              borderRadius: AppTheme.radiusXl)),
                      Positioned.fill(
                          child:
                              Container(color: Colors.black.withOpacity(0.35))),
                      Center(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                            ScaleTransition(
                                scale: _pa,
                                child: Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                        color: AppTheme.gold,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                              color: AppTheme.gold
                                                  .withOpacity(0.5),
                                              blurRadius: 20,
                                              spreadRadius: 4)
                                        ]),
                                    child: const Icon(
                                        Icons.delivery_dining_rounded,
                                        color: Colors.white,
                                        size: 28))),
                            const SizedBox(height: 8),
                            Text('Rider is on the way',
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14)),
                          ])),
                    ]))),
            const SizedBox(height: 14),

            // ETA Card
            _infoCard(Icons.access_time_rounded, const Color(0xFFFFF8E1),
                AppTheme.gold, 'Estimated Delivery Time', '30 - 45 minutes'),
            const SizedBox(height: 10),

            // Address Card
            _infoCard(
                Icons.location_on_rounded,
                const Color(0xFFE8F5E9),
                AppTheme.success,
                'Delivery Address',
                'House 45, Block B, Gulberg III, Lahore'),
            const SizedBox(height: 20),

            Align(
                alignment: Alignment.centerLeft,
                child: Text('Order Status',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark))),
            const SizedBox(height: 12),

            // Timeline
            Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: AppTheme.bgWhite,
                    borderRadius: AppTheme.radiusXl,
                    border: Border.all(color: AppTheme.divider),
                    boxShadow: AppTheme.cardShadow),
                child: Column(
                    children: List.generate(_steps.length, (i) {
                  final s = _steps[i];
                  final done = i <= _step;
                  final cur = i == _step;
                  final last = i == _steps.length - 1;
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(children: [
                          AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                  color:
                                      done ? AppTheme.gold : AppTheme.bgInput,
                                  shape: BoxShape.circle,
                                  boxShadow: cur
                                      ? [
                                          BoxShadow(
                                              color: AppTheme.gold
                                                  .withOpacity(0.35),
                                              blurRadius: 12,
                                              spreadRadius: 2)
                                        ]
                                      : null),
                              child: Icon(s['icon'] as IconData,
                                  color:
                                      done ? Colors.white : AppTheme.textMuted,
                                  size: 22)),
                          if (!last)
                            AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 3,
                                height: 52,
                                decoration: BoxDecoration(
                                    color: i < _step
                                        ? AppTheme.gold
                                        : AppTheme.divider,
                                    borderRadius: AppTheme.radiusFull)),
                        ]),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Padding(
                                padding:
                                    const EdgeInsets.only(top: 8, bottom: 20),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Text(s['title'] as String,
                                            style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: done
                                                    ? AppTheme.textDark
                                                    : AppTheme.textMuted)),
                                        if (cur) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                              decoration: const BoxDecoration(
                                                  color: Color(0xFFFFF8E1),
                                                  borderRadius:
                                                      AppTheme.radiusFull),
                                              child: Text('In Progress',
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppTheme.gold))),
                                        ],
                                      ]),
                                      const SizedBox(height: 3),
                                      Text(s['desc'] as String,
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: AppTheme.textMuted)),
                                      const SizedBox(height: 4),
                                      Row(children: [
                                        Icon(Icons.access_time,
                                            size: 11,
                                            color: done
                                                ? AppTheme.gold
                                                : AppTheme.textMuted),
                                        const SizedBox(width: 4),
                                        Text(s['time'] as String,
                                            style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                color: done
                                                    ? AppTheme.gold
                                                    : AppTheme.textMuted,
                                                fontWeight: FontWeight.w600)),
                                      ]),
                                    ]))),
                      ]);
                }))),
            const SizedBox(height: 24),

            GoldButton(
                label: 'Back to Home',
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/home', (_) => false)),
            const SizedBox(height: 24),
          ])),
    );
  }

  Widget _infoCard(IconData icon, Color bg, Color iconColor, String label,
          String value) =>
      Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppTheme.bgWhite,
              borderRadius: AppTheme.radiusMd,
              border: Border.all(color: AppTheme.divider),
              boxShadow: AppTheme.cardShadow),
          child: Row(children: [
            Container(
                width: 46,
                height: 46,
                decoration:
                    BoxDecoration(color: bg, borderRadius: AppTheme.radiusMd),
                child: Icon(icon, color: iconColor, size: 24)),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(label,
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppTheme.textMuted)),
                  Text(value,
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                ])),
          ]));
}
