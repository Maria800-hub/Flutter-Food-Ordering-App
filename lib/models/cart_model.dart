class FoodItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String description;
  final double rating;
  final int reviews;
  final String prepTime;
  final List<String> ingredients;
  final String calories;

  FoodItem(
      {required this.id,
      required this.name,
      required this.category,
      required this.price,
      required this.imageUrl,
      required this.description,
      this.rating = 4.5,
      this.reviews = 120,
      this.prepTime = '20-30 min',
      this.ingredients = const [],
      this.calories = '450 kcal'});
}

class CartItem {
  final FoodItem foodItem;
  int quantity;
  CartItem({required this.foodItem, this.quantity = 1});
  double get totalPrice => foodItem.price * quantity;
}

class CartModel {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);
  double get totalPrice => _items.fold(0.0, (s, i) => s + i.totalPrice);

  void addItem(FoodItem f) {
    final idx = _items.indexWhere((i) => i.foodItem.id == f.id);
    idx != -1 ? _items[idx].quantity++ : _items.add(CartItem(foodItem: f));
  }

  void removeItem(String id) => _items.removeWhere((i) => i.foodItem.id == id);
  void increaseQuantity(String id) {
    final idx = _items.indexWhere((i) => i.foodItem.id == id);
    if (idx != -1) _items[idx].quantity++;
  }

  void decreaseQuantity(String id) {
    final idx = _items.indexWhere((i) => i.foodItem.id == id);
    if (idx != -1) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
    }
  }

  void clear() => _items.clear();
  bool containsItem(String id) => _items.any((i) => i.foodItem.id == id);
  int quantityOf(String id) {
    final idx = _items.indexWhere((i) => i.foodItem.id == id);
    return idx != -1 ? _items[idx].quantity : 0;
  }
}

final List<FoodItem> sampleFoodItems = [
  FoodItem(
      id: '1',
      name: 'Chicken Burger',
      category: 'Burgers',
      price: 599,
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&q=80',
      description: 'Juicy grilled chicken breast with fresh lettuce, tomato, and our signature sauce on a toasted brioche bun.',
      rating: 4.7,
      reviews: 238,
      prepTime: '15-20 min',
      calories: '520 kcal',
      ingredients: [
        'Chicken Breast',
        'Brioche Bun',
        'Lettuce',
        'Tomato',
        'Special Sauce',
        'Pickles'
      ]),
  FoodItem(
      id: '2',
      name: 'Pepperoni Pizza',
      category: 'Pizza',
      price: 899,
      imageUrl:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&q=80',
      description: 'Classic Italian-style pizza loaded with premium pepperoni, mozzarella cheese, and rich tomato sauce.',
      rating: 4.8,
      reviews: 312,
      prepTime: '20-25 min',
      calories: '780 kcal',
      ingredients: [
        'Pizza Dough',
        'Tomato Sauce',
        'Mozzarella',
        'Pepperoni',
        'Oregano',
        'Olive Oil'
      ]),
  FoodItem(
      id: '3',
      name: 'Beef Shawarma',
      category: 'Wraps',
      price: 449,
      imageUrl:
          'https://images.unsplash.com/photo-1529006557810-274b9b2fc783?w=400&q=80',
      description: 'Tender marinated beef strips with garlic sauce, pickles, and fresh vegetables in a warm pita wrap.',
      rating: 4.6,
      reviews: 185,
      prepTime: '10-15 min',
      calories: '480 kcal',
      ingredients: [
        'Beef',
        'Pita Bread',
        'Garlic Sauce',
        'Pickles',
        'Tomatoes',
        'Onions',
        'Spices'
      ]),
  FoodItem(
      id: '4',
      name: 'Chicken Biryani',
      category: 'Rice',
      price: 549,
      imageUrl:
          'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=400&q=80',
      description:
          'Aromatic basmati rice cooked with tender chicken, saffron, and a blend of authentic Pakistani spices.',
      rating: 4.9,
      reviews: 427,
      prepTime: '30-40 min',
      calories: '650 kcal',
      ingredients: [
        'Basmati Rice',
        'Chicken',
        'Saffron',
        'Whole Spices',
        'Caramelized Onions',
        'Mint',
        'Yogurt'
      ]),
  FoodItem(
      id: '5',
      name: 'Zinger Burger',
      category: 'Burgers',
      price: 499,
      imageUrl:
          'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400&q=80',
      description: 'Extra-crispy spiced chicken fillet with coleslaw, jalapeños, and zesty mayo in a sesame bun.',
      rating: 4.5,
      reviews: 196,
      prepTime: '15-20 min',
      calories: '590 kcal',
      ingredients: [
        'Crispy Chicken',
        'Sesame Bun',
        'Coleslaw',
        'Jalapeños',
        'Zesty Mayo',
        'Lettuce'
      ]),
  FoodItem(
      id: '6',
      name: 'BBQ Wings',
      category: 'Starters',
      price: 649,
      imageUrl:
          'https://images.unsplash.com/photo-1608039755401-742074f0548d?w=400&q=80',
      description: 'Smoky BBQ glazed crispy chicken wings served with dipping sauce.',
      rating: 4.7,
      reviews: 203,
      prepTime: '20-25 min',
      calories: '560 kcal',
      ingredients: [
        'Chicken Wings',
        'BBQ Sauce',
        'Garlic',
        'Butter',
        'Cayenne',
        'Dipping Sauce'
      ]),
  FoodItem(
      id: '7',
      name: 'Pasta Alfredo',
      category: 'Pasta',
      price: 749,
      imageUrl:
          'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=400&q=80',
      description: 'Creamy fettuccine pasta in a rich Parmesan Alfredo sauce, topped with grilled chicken strips.',
      rating: 4.4,
      reviews: 142,
      prepTime: '20-25 min',
      calories: '720 kcal',
      ingredients: [
        'Fettuccine',
        'Heavy Cream',
        'Parmesan',
        'Butter',
        'Garlic',
        'Grilled Chicken'
      ]),
  FoodItem(
      id: '8',
      name: 'Caesar Salad',
      category: 'Salads',
      price: 399,
      imageUrl:
          'https://images.unsplash.com/photo-1512852939750-1305098529bf?w=400&q=80',
      description:
          'Crisp romaine lettuce with house-made Caesar dressing, croutons, and shaved Parmesan.',
      rating: 4.3,
      reviews: 98,
      prepTime: '10 min',
      calories: '290 kcal',
      ingredients: [
        'Romaine Lettuce',
        'Caesar Dressing',
        'Croutons',
        'Parmesan',
        'Lemon',
        'Black Pepper'
      ]),
  FoodItem(
      id: '9',
      name: 'Chocolate Lava Cake',
      category: 'Desserts',
      price: 349,
      imageUrl:
          'https://images.unsplash.com/photo-1624353365286-3f8d62daad51?w=400&q=80',
      description: 'Warm Belgian chocolate cake with a gooey molten center, served with vanilla ice cream.',
      rating: 4.9,
      reviews: 289,
      prepTime: '15-20 min',
      calories: '380 kcal',
      ingredients: [
        'Belgian Chocolate',
        'Butter',
        'Eggs',
        'Flour',
        'Vanilla',
        'Ice Cream'
      ]),
  FoodItem(
      id: '10',
      name: 'Mango Smoothie',
      category: 'Drinks',
      price: 299,
      imageUrl:
          'https://images.unsplash.com/photo-1546173159-315724a31696?w=400&q=80',
      description: 'Thick, refreshing blend of fresh Chaunsa mangoes with chilled milk and a hint of honey.',
      rating: 4.6,
      reviews: 167,
      prepTime: '5 min',
      calories: '180 kcal',
      ingredients: ['Fresh Mango', 'Whole Milk', 'Honey', 'Ice', 'Cardamom']),
];

final List<FoodItem> popularItems = [
  sampleFoodItems[0],
  sampleFoodItems[1],
  sampleFoodItems[3],
  sampleFoodItems[4]
];
final List<FoodItem> bestSellerItems = [
  sampleFoodItems[2],
  sampleFoodItems[5],
  sampleFoodItems[6]
];
