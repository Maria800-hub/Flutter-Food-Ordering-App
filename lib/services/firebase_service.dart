import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../models/cart_model.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _store = FirebaseStorage.instance;

  // ── Collections ────────────────────────────────────────────────────────
  static CollectionReference get _users => _db.collection('users');
  static CollectionReference get _orders => _db.collection('orders');
  static CollectionReference get _menu => _db.collection('menu');
  static CollectionReference get _reviews => _db.collection('reviews');

  // ─────────────────────────────────────────────────────────────────────
  // AUTH
  // ─────────────────────────────────────────────────────────────────────
  static Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await cred.user!.updateDisplayName(fullName);

    final user = UserModel(
      uid: cred.user!.uid,
      fullName: fullName,
      email: email,
      phone: phone,
      createdAt: DateTime.now(),
    );

    // 🔥 IMPORTANT: role add here
    await _users.doc(user.uid).set({
      ...user.toMap(),
      'role': 'user', // default role
    });

    return user;
  }

  static Future<String> getUserRole(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return "user";
    return doc['role'] ?? "user";
  }

  static Future<UserModel> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    final doc = await _users.doc(cred.user!.uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    // Create user doc if missing
    final user = UserModel(
      uid: cred.user!.uid,
      fullName: cred.user!.displayName ?? '',
      email: email,
      phone: '',
      createdAt: DateTime.now(),
    );
    await _users.doc(user.uid).set(user.toMap());
    return user;
  }

  static Future<void> logout() => _auth.signOut();

  static Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────────────────────────────
  // USER PROFILE
  // ─────────────────────────────────────────────────────────────────────
  static Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _users.doc(uid).update(data);

  static Future<String?> uploadProfilePhoto(String uid, File file) async {
    final ref = _store.ref('profile_photos/$uid.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();
    await _users.doc(uid).update({'photoUrl': url});
    return url;
  }

  // ─────────────────────────────────────────────────────────────────────
  // ADDRESSES
  // ─────────────────────────────────────────────────────────────────────
  static Future<void> addAddress(String uid, DeliveryAddress address) async {
    final user = await getUser(uid);
    if (user == null) return;
    final addresses = [...user.addresses, address];
    await _users
        .doc(uid)
        .update({'addresses': addresses.map((a) => a.toMap()).toList()});
  }

  static Future<void> updateAddress(String uid, DeliveryAddress address) async {
    final user = await getUser(uid);
    if (user == null) return;
    final addresses =
        user.addresses.map((a) => a.id == address.id ? address : a).toList();
    await _users
        .doc(uid)
        .update({'addresses': addresses.map((a) => a.toMap()).toList()});
  }

  static Future<void> deleteAddress(String uid, String addressId) async {
    final user = await getUser(uid);
    if (user == null) return;
    final addresses = user.addresses.where((a) => a.id != addressId).toList();
    await _users
        .doc(uid)
        .update({'addresses': addresses.map((a) => a.toMap()).toList()});
  }

  static Future<void> setDefaultAddress(String uid, String addressId) async {
    final user = await getUser(uid);
    if (user == null) return;
    final addresses = user.addresses
        .map((a) => DeliveryAddress(
              id: a.id,
              label: a.label,
              address: a.address,
              city: a.city,
              isDefault: a.id == addressId,
            ))
        .toList();
    await _users
        .doc(uid)
        .update({'addresses': addresses.map((a) => a.toMap()).toList()});
  }

  // ─────────────────────────────────────────────────────────────────────
  // FAVORITES
  // ─────────────────────────────────────────────────────────────────────
  static Future<void> toggleFavorite(String uid, String foodId) async {
    final user = await getUser(uid);
    if (user == null) return;
    final favs = [...user.favoriteIds];
    favs.contains(foodId) ? favs.remove(foodId) : favs.add(foodId);
    await _users.doc(uid).update({'favoriteIds': favs});
  }

  static Future<List<String>> getFavorites(String uid) async {
    final user = await getUser(uid);
    return user?.favoriteIds ?? [];
  }

  // ─────────────────────────────────────────────────────────────────────
  // ORDERS
  // ─────────────────────────────────────────────────────────────────────
  static Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItem> cartItems,
    required String deliveryAddress,
    required String paymentMethod,
    required double deliveryFee,
  }) async {
    final orderId =
        'FR${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    final subtotal = cartItems.fold(0.0, (s, i) => s + i.totalPrice);
    final order = OrderModel(
      orderId: orderId,
      userId: userId,
      items: cartItems
          .map((ci) => OrderItem(
                foodId: ci.foodItem.id,
                name: ci.foodItem.name,
                imageUrl: ci.foodItem.imageUrl,
                price: ci.foodItem.price,
                quantity: ci.quantity,
              ))
          .toList(),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: subtotal + deliveryFee,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    await _orders.doc(orderId).set(order.toMap());
    return order;
  }

  static Future<List<OrderModel>> getOrderHistory(String userId) async {
    final snap = await _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => OrderModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  static Stream<OrderModel?> trackOrder(String orderId) =>
      _orders.doc(orderId).snapshots().map((s) => s.exists
          ? OrderModel.fromMap(s.data() as Map<String, dynamic>)
          : null);

  static Future<void> updateOrderStatus(String orderId, String status) =>
      _orders.doc(orderId).update({
        'status': status,
        if (status == 'delivered') 'deliveredAt': Timestamp.now()
      });

  static Future<void> cancelOrder(String orderId) =>
      _orders.doc(orderId).update({'status': 'cancelled'});

  // ─────────────────────────────────────────────────────────────────────
  // RATINGS
  // ─────────────────────────────────────────────────────────────────────
  static Future<void> rateOrder({
    required String orderId,
    required double rating,
    required String review,
  }) async {
    await _orders.doc(orderId).update({'rating': rating, 'review': review});
    await _reviews.add({
      'orderId': orderId,
      'rating': rating,
      'review': review,
      'createdAt': Timestamp.now(),
    });
  }

  // ─────────────────────────────────────────────────────────────────────
  // MENU (optional Firestore menu)
  // ─────────────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getMenuItems() async {
    final snap = await _menu.where('isAvailable', isEqualTo: true).get();
    return snap.docs.map((d) => d.data() as Map<String, dynamic>).toList();
  }
}
