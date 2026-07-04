import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ad_provider.dart';
import '../theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTimerAd extends StatelessWidget {
  final Widget child;

  const AdminTimerAd({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdProvider>(
      builder: (context, adProvider, _) {
        return Stack(
          children: [
            child,

            // Ad overlay
            if (adProvider.isShowing)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.85),
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.all(30),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.bgWhite,
                        borderRadius: AppTheme.radiusXl,
                        boxShadow: AppTheme.elevatedShadow,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ad content
                          Container(
                            height: 120,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: AppTheme.goldGradient,
                              borderRadius: AppTheme.radiusLg,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.ads_click_rounded,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    adProvider.config.customMessage ??
                                        '✨ Special Offer!',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Get 20% off your next order',
                                    style: GoogleFonts.poppins(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Timer progress
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: adProvider.secondsElapsed /
                                      adProvider.config.durationSeconds,
                                  backgroundColor: AppTheme.bgInput,
                                  color: AppTheme.gold,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${adProvider.secondsElapsed}/${adProvider.config.durationSeconds}s',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Close button
                          GestureDetector(
                            onTap: () {
                              // Skip ad
                            },
                            child: Text(
                              'Skip Ad',
                              style: GoogleFonts.poppins(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
