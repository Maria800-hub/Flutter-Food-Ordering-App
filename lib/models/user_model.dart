import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String? photoUrl;
  final List<String> favoriteIds;
  final List<DeliveryAddress> addresses;
  final bool isGuest;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    this.photoUrl,
    this.favoriteIds = const [],
    this.addresses = const [],
    this.isGuest = false,
    required this.createdAt,
  });

  factory UserModel.guest() => UserModel(
    uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
    fullName: 'Guest User',
    email: 'guest@foodrush.com',
    phone: '',
    isGuest: true,
    createdAt: DateTime.now(),
  );

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    uid: map['uid'] ?? '',
    fullName: map['fullName'] ?? '',
    email: map['email'] ?? '',
    phone: map['phone'] ?? '',
    photoUrl: map['photoUrl'],
    favoriteIds: List<String>.from(map['favoriteIds'] ?? []),
    addresses: (map['addresses'] as List<dynamic>? ?? [])
        .map((a) => DeliveryAddress.fromMap(a as Map<String, dynamic>))
        .toList(),
    isGuest: map['isGuest'] ?? false,
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'photoUrl': photoUrl,
    'favoriteIds': favoriteIds,
    'addresses': addresses.map((a) => a.toMap()).toList(),
    'isGuest': isGuest,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  UserModel copyWith({
    String? fullName, String? email, String? phone, String? photoUrl,
    List<String>? favoriteIds, List<DeliveryAddress>? addresses,
  }) => UserModel(
    uid: uid, isGuest: isGuest, createdAt: createdAt,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    photoUrl: photoUrl ?? this.photoUrl,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    addresses: addresses ?? this.addresses,
  );
}

class DeliveryAddress {
  final String id;
  final String label;   // Home / Work / Other
  final String address;
  final String city;
  final bool isDefault;

  DeliveryAddress({
    required this.id, required this.label,
    required this.address, required this.city, this.isDefault = false,
  });

  factory DeliveryAddress.fromMap(Map<String, dynamic> m) => DeliveryAddress(
    id: m['id'] ?? '', label: m['label'] ?? '',
    address: m['address'] ?? '', city: m['city'] ?? '',
    isDefault: m['isDefault'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'label': label, 'address': address, 'city': city, 'isDefault': isDefault,
  };
}

// ── Order Model ────────────────────────────────────────────────────────────
class OrderModel {
  final String orderId;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String deliveryAddress;
  final String paymentMethod;
  final String status; // pending / preparing / out_for_delivery / delivered / cancelled
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final double? rating;
  final String? review;

  OrderModel({
    required this.orderId, required this.userId, required this.items,
    required this.subtotal, required this.deliveryFee, required this.total,
    required this.deliveryAddress, required this.paymentMethod,
    this.status = 'pending', required this.createdAt,
    this.deliveredAt, this.rating, this.review,
  });

  factory OrderModel.fromMap(Map<String, dynamic> m) => OrderModel(
    orderId: m['orderId'] ?? '',
    userId: m['userId'] ?? '',
    items: (m['items'] as List<dynamic>? ?? []).map((i) => OrderItem.fromMap(i)).toList(),
    subtotal: (m['subtotal'] as num?)?.toDouble() ?? 0,
    deliveryFee: (m['deliveryFee'] as num?)?.toDouble() ?? 0,
    total: (m['total'] as num?)?.toDouble() ?? 0,
    deliveryAddress: m['deliveryAddress'] ?? '',
    paymentMethod: m['paymentMethod'] ?? '',
    status: m['status'] ?? 'pending',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    deliveredAt: (m['deliveredAt'] as Timestamp?)?.toDate(),
    rating: (m['rating'] as num?)?.toDouble(),
    review: m['review'],
  );

  Map<String, dynamic> toMap() => {
    'orderId': orderId, 'userId': userId,
    'items': items.map((i) => i.toMap()).toList(),
    'subtotal': subtotal, 'deliveryFee': deliveryFee, 'total': total,
    'deliveryAddress': deliveryAddress, 'paymentMethod': paymentMethod,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
    'deliveredAt': deliveredAt != null ? Timestamp.fromDate(deliveredAt!) : null,
    'rating': rating, 'review': review,
  };

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Order Confirmed';
      case 'preparing': return 'Preparing';
      case 'out_for_delivery': return 'Out for Delivery';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }
}

class OrderItem {
  final String foodId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;

  OrderItem({required this.foodId, required this.name, required this.imageUrl, required this.price, required this.quantity});

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    foodId: m['foodId'] ?? '', name: m['name'] ?? '',
    imageUrl: m['imageUrl'] ?? '',
    price: (m['price'] as num?)?.toDouble() ?? 0,
    quantity: m['quantity'] ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'foodId': foodId, 'name': name, 'imageUrl': imageUrl,
    'price': price, 'quantity': quantity,
  };

  double get totalPrice => price * quantity;
}
