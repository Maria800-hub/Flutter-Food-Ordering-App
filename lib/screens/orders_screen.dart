import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<OrderModel> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null || auth.isGuest) {
      setState(() => _loading = false);
      return;
    }
    final orders = await FirebaseService.getOrderHistory(auth.user!.uid);
    setState(() {
      _orders = orders;
      _loading = false;
    });
  }

  List<OrderModel> _filter(List<String> statuses) =>
      _orders.where((o) => statuses.contains(o.status)).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgWhite,
        leading:
            const Padding(padding: EdgeInsets.all(8), child: AppBackButton()),
        title: Text('My Orders',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, color: AppTheme.textDark)),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppTheme.gold,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.gold,
          labelStyle:
              GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Delivered'),
            Tab(text: 'Cancelled')
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : context.read<AuthProvider>().isGuest
              ? _guestPlaceholder()
              : TabBarView(controller: _tab, children: [
                  _orderList(
                      _filter(['pending', 'preparing', 'out_for_delivery'])),
                  _orderList(_filter(['delivered'])),
                  _orderList(_filter(['cancelled'])),
                ]),
    );
  }

  Widget _orderList(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.receipt_long_outlined,
            size: 60, color: AppTheme.textMuted),
        const SizedBox(height: 12),
        Text('No orders here',
            style:
                GoogleFonts.poppins(color: AppTheme.textMuted, fontSize: 16)),
      ]));
    }
    return RefreshIndicator(
        color: AppTheme.gold,
        onRefresh: _loadOrders,
        child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, i) => _orderCard(orders[i])));
  }

  Widget _orderCard(OrderModel o) {
    final statusColor = o.status == 'delivered'
        ? AppTheme.success
        : o.status == 'cancelled'
            ? AppTheme.danger
            : AppTheme.gold;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
          color: AppTheme.bgWhite,
          borderRadius: AppTheme.radiusLg,
          border: Border.all(color: AppTheme.divider),
          boxShadow: AppTheme.cardShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('#${o.orderId}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppTheme.textDark)),
                    Text(_formatDate(o.createdAt),
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppTheme.textMuted)),
                  ])),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: AppTheme.radiusFull),
                  child: Text(o.statusLabel,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor))),
            ])),
        const Divider(height: 1),
        // Items
        Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              ...o.items.take(2).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    FoodImage(
                        url: item.imageUrl,
                        width: 44,
                        height: 44,
                        borderRadius: AppTheme.radiusSm),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text('${item.name} x${item.quantity}',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppTheme.textMed))),
                    Text('Rs. ${item.totalPrice.toInt()}',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark)),
                  ]))),
              if (o.items.length > 2)
                Text('+ ${o.items.length - 2} more items',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppTheme.textMuted)),
            ])),
        const Divider(height: 1),
        // Footer
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Text('Total: Rs. ${o.total.toInt()}',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.gold)),
              const Spacer(),
              if (o.status == 'delivered' && o.rating == null)
                _actionBtn(
                    'Rate Order',
                    AppTheme.gold,
                    () => Navigator.pushNamed(context, '/rate-order',
                        arguments: o.orderId)),
              if (o.status == 'out_for_delivery')
                _actionBtn(
                    'Track',
                    AppTheme.green,
                    () => Navigator.pushNamed(context, '/live-tracking',
                        arguments: o.orderId)),
              if (o.status == 'pending' || o.status == 'preparing')
                _actionBtn('Track', AppTheme.gold,
                    () => Navigator.pushNamed(context, '/track-order')),
            ])),
      ]),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                  color: color, borderRadius: AppTheme.radiusFull),
              child: Text(label,
                  style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700))));

  Widget _guestPlaceholder() => Center(
      child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.lock_outline_rounded,
                size: 72, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text('Login to see your orders',
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            const SizedBox(height: 8),
            Text('Create an account to track and manage all your orders.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 24),
            GoldButton(
                label: 'Login / Sign Up',
                onTap: () => Navigator.pushNamed(context, '/login')),
          ])));

  String _formatDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}  ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
}
