import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  List<DeliveryAddress> _addresses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      setState(() => _loading = false);
      return;
    }
    final user = await FirebaseService.getUser(auth.user!.uid);
    setState(() {
      _addresses = user?.addresses ?? [];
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
        title: Text('Delivery Addresses',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : Column(children: [
              Expanded(
                  child: _addresses.isEmpty
                      ? Center(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                              const Icon(Icons.location_off_outlined,
                                  size: 64, color: AppTheme.textMuted),
                              const SizedBox(height: 12),
                              Text('No saved addresses',
                                  style: GoogleFonts.poppins(
                                      fontSize: 16, color: AppTheme.textMuted)),
                            ]))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _addresses.length,
                          itemBuilder: (_, i) => _addressCard(_addresses[i]))),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: GoldButton(
                      label: 'Add New Address',
                      icon: const Icon(Icons.add_location_alt_outlined,
                          color: Colors.white),
                      onTap: () => _showAddSheet())),
            ]),
    );
  }

  Widget _addressCard(DeliveryAddress a) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
          color: AppTheme.bgWhite,
          borderRadius: AppTheme.radiusLg,
          border: Border.all(
              color: a.isDefault ? AppTheme.gold : AppTheme.divider,
              width: a.isDefault ? 1.5 : 1),
          boxShadow: AppTheme.cardShadow),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: a.isDefault ? const Color(0xFFFFF8E1) : AppTheme.bgInput,
                borderRadius: AppTheme.radiusMd),
            child: Icon(_labelIcon(a.label),
                color: a.isDefault ? AppTheme.gold : AppTheme.textMuted,
                size: 22)),
        title: Row(children: [
          Text(a.label,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.textDark)),
          if (a.isDefault) ...[
            const SizedBox(width: 8),
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.12),
                    borderRadius: AppTheme.radiusFull),
                child: Text('Default',
                    style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.gold)))
          ],
        ]),
        subtitle:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 4),
          Text(a.address,
              style:
                  GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMed)),
          Text(a.city,
              style:
                  GoogleFonts.poppins(fontSize: 12, color: AppTheme.textMuted)),
        ]),
        trailing: PopupMenuButton<String>(
            onSelected: (v) => _handleMenu(v, a),
            itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'default',
                      child:
                          Text('Set as Default', style: GoogleFonts.poppins())),
                  PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit', style: GoogleFonts.poppins())),
                  PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style: GoogleFonts.poppins(color: AppTheme.danger))),
                ],
            child: const Icon(Icons.more_vert, color: AppTheme.textMuted)),
      ));

  IconData _labelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  void _handleMenu(String action, DeliveryAddress a) async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) return;
    if (action == 'default') {
      await FirebaseService.setDefaultAddress(auth.user!.uid, a.id);
      _load();
    } else if (action == 'delete') {
      await FirebaseService.deleteAddress(auth.user!.uid, a.id);
      _load();
    } else if (action == 'edit') {
      _showAddSheet(existing: a);
    }
  }

  void _showAddSheet({DeliveryAddress? existing}) {
    final labelCtrl = TextEditingController(text: existing?.label ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    String selectedLabel = existing?.label ?? 'Home';

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppTheme.bgWhite,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, setModalState) => Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          existing == null ? 'Add New Address' : 'Edit Address',
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark)),
                      const SizedBox(height: 16),
                      // Label selector
                      Row(
                          children: ['Home', 'Work', 'Other']
                              .map((lbl) => GestureDetector(
                                    onTap: () {
                                      setModalState(() => selectedLabel = lbl);
                                      labelCtrl.text = lbl;
                                    },
                                    child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                            color: selectedLabel == lbl
                                                ? AppTheme.gold
                                                : AppTheme.bgInput,
                                            borderRadius: AppTheme.radiusFull),
                                        child: Text(lbl,
                                            style: GoogleFonts.poppins(
                                                color: selectedLabel == lbl
                                                    ? Colors.white
                                                    : AppTheme.textMuted,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13))),
                                  ))
                              .toList()),
                      const SizedBox(height: 14),
                      TextField(
                          controller: addressCtrl,
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: AppTheme.textDark),
                          decoration: const InputDecoration(
                              hintText: 'Street address',
                              prefixIcon: Icon(Icons.home_outlined))),
                      const SizedBox(height: 12),
                      TextField(
                          controller: cityCtrl,
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: AppTheme.textDark),
                          decoration: const InputDecoration(
                              hintText: 'City',
                              prefixIcon: Icon(Icons.location_city_outlined))),
                      const SizedBox(height: 20),
                      GoldButton(
                          label: existing == null
                              ? 'Save Address'
                              : 'Update Address',
                          onTap: () async {
                            final auth = context.read<AuthProvider>();
                            if (auth.user == null ||
                                addressCtrl.text.isEmpty ||
                                cityCtrl.text.isEmpty) return;
                            final addr = DeliveryAddress(
                                id: existing?.id ??
                                    DateTime.now()
                                        .millisecondsSinceEpoch
                                        .toString(),
                                label: selectedLabel,
                                address: addressCtrl.text,
                                city: cityCtrl.text);
                            if (existing == null) {
                              await FirebaseService.addAddress(
                                  auth.user!.uid, addr);
                            } else {
                              await FirebaseService.updateAddress(
                                  auth.user!.uid, addr);
                            }
                            Navigator.pop(ctx);
                            _load();
                          }),
                    ]))));
  }
}
