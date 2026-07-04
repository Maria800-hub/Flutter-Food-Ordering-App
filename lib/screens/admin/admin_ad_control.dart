import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/ad_provider.dart';
import '../../models/ad_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_timer_ad.dart'; // ✅ ADD THIS IMPORT

class AdminAdControlScreen extends StatefulWidget {
  const AdminAdControlScreen({super.key});

  @override
  State<AdminAdControlScreen> createState() => _AdminAdControlScreenState();
}

class _AdminAdControlScreenState extends State<AdminAdControlScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isEnabled = true;
  int _showAfterSeconds = 10;
  int _showEveryMinutes = 5;
  int _durationSeconds = 5;
  String _customMessage = '';

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() => _loading = true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('config')
          .doc('ad_settings')
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          _isEnabled = data['isEnabled'] ?? true;
          _showAfterSeconds = data['showAfterSeconds'] ?? 10;
          _showEveryMinutes = data['showEveryMinutes'] ?? 5;
          _durationSeconds = data['durationSeconds'] ?? 5;
          _customMessage = data['customMessage'] ?? '';
          _loading = false;
        });
      } else {
        await FirebaseFirestore.instance
            .collection('config')
            .doc('ad_settings')
            .set({
          'isEnabled': true,
          'showAfterSeconds': 10,
          'showEveryMinutes': 5,
          'durationSeconds': 5,
          'customMessage': '🔥 Special Offer!',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        setState(() => _loading = false);
      }
    } catch (e) {
      debugPrint('❌ Error loading config: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    try {
      await FirebaseFirestore.instance
          .collection('config')
          .doc('ad_settings')
          .set({
        'isEnabled': _isEnabled,
        'showAfterSeconds': _showAfterSeconds,
        'showEveryMinutes': _showEveryMinutes,
        'durationSeconds': _durationSeconds,
        'customMessage': _customMessage,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Ad settings updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adProvider = context.watch<AdProvider>();

    if (_loading) {
      return const Scaffold(
        backgroundColor: AppTheme.bgLight,
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }

    // ✅ WRAPPED WITH AdminTimerAd
    return AdminTimerAd(
      child: Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(
          title: Text(
            'Ad Control Panel',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          backgroundColor: AppTheme.bgWhite,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ad Status',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isEnabled ? '🟢 Active' : '🔴 Inactive',
                                style: GoogleFonts.poppins(
                                  color: _isEnabled ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (_isEnabled && adProvider.isShowing)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '📢 Ad is currently showing!',
                                    style: GoogleFonts.poppins(
                                      color: AppTheme.gold,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Switch(
                            value: _isEnabled,
                            onChanged: (val) {
                              setState(() => _isEnabled = val);
                            },
                            activeColor: AppTheme.gold,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Show After Seconds
                  TextFormField(
                    initialValue: _showAfterSeconds.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Show Ad After (seconds)',
                      hintText: '10',
                      prefixIcon: Icon(Icons.timer_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _showAfterSeconds = int.parse(v!),
                  ),

                  const SizedBox(height: 16),

                  // Show Every Minutes
                  TextFormField(
                    initialValue: _showEveryMinutes.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Repeat Ad Every (minutes)',
                      hintText: '5',
                      prefixIcon: Icon(Icons.repeat_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _showEveryMinutes = int.parse(v!),
                  ),

                  const SizedBox(height: 16),

                  // Duration
                  TextFormField(
                    initialValue: _durationSeconds.toString(),
                    decoration: const InputDecoration(
                      labelText: 'Ad Display Duration (seconds)',
                      hintText: '5',
                      prefixIcon: Icon(Icons.hourglass_top_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _durationSeconds = int.parse(v!),
                  ),

                  const SizedBox(height: 16),

                  // Custom Message
                  TextFormField(
                    initialValue: _customMessage,
                    decoration: const InputDecoration(
                      labelText: 'Custom Ad Message',
                      hintText: 'Special offer!',
                      prefixIcon: Icon(Icons.message_outlined),
                    ),
                    maxLines: 2,
                    onSaved: (v) => _customMessage = v ?? '',
                  ),

                  const SizedBox(height: 30),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _saveConfig,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.gold,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppTheme.radiusBtn,
                        ),
                      ),
                      child: Text(
                        'Save Settings',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Test Ad Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton(
                      onPressed: adProvider.isShowing
                          ? null
                          : () {
                              adProvider.triggerAd();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('📢 Testing ad...'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: AppTheme.radiusBtn,
                        ),
                      ),
                      child: Text(
                        adProvider.isShowing ? 'Ad Showing...' : 'Test Ad Now',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: AppTheme.radiusMd,
                      border: Border.all(
                        color: AppTheme.gold.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppTheme.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Changes will reflect instantly on all users\' devices.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
