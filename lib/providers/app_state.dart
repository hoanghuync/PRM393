import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:flutter/foundation.dart';

import '../core/constants/mock_data.dart';
import '../models/rustic_models.dart';
import '../services/firebase_service.dart';

class AppState extends ChangeNotifier {
  AppState({FirebaseService? firebaseService, bool? useFirebase}) {
    final shouldUseFirebase = useFirebase ?? Firebase.apps.isNotEmpty;
    if (shouldUseFirebase) {
      _firebase = firebaseService ?? FirebaseService();
      loading = true;
      unawaited(_initializeFirebase());
    } else {
      _loadMockData();
    }
  }

  FirebaseService? _firebase;
  final List<StreamSubscription<dynamic>> _publicSubscriptions = [];
  final List<StreamSubscription<dynamic>> _privateSubscriptions = [];

  RusticUser? currentUser;
  bool get isAuthenticated => currentUser != null;
  bool get isAdmin => currentUser?.isAdmin ?? false;
  bool get usesFirebase => _firebase != null;

  final List<CategoryModel> categories = [];
  final List<MenuItemModel2> menuItems = [];
  final List<PromotionModel> promotions = [];
  final List<RestaurantTableModel2> tables = [];
  final List<BookingModel2> bookings = [];
  final List<OrderModel2> orders = [];
  final List<ReviewModel> reviews = [];
  final Map<String, CartItemModel> cart = {};
  final Set<String> favorites = {};

  bool loading = false;
  String? error;

  void _loadMockData() {
    currentUser = MockData.currentUser;
    categories.addAll(MockData.categories);
    menuItems.addAll(MockData.menuItems);
    promotions.addAll(MockData.promotions);
    tables.addAll(MockData.tables);
    bookings.addAll(MockData.bookings);
    orders.addAll(MockData.orders);
    reviews.addAll(MockData.reviews);
  }

  Future<void> _initializeFirebase() async {
    final firebase = _firebase!;

    try {
      final restoredUser = await firebase.loadAuthenticatedUser();
      if (restoredUser != null) {
        await _activateUser(restoredUser);
      } else if (firebase.authenticatedUser != null) {
        await firebase.signOut();
      }
    } catch (exception) {
      _recordError(exception);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _subscribePublicData(FirebaseService firebase) {
    _bind(
      firebase.watchCategories(),
      (items) => _replace(categories, items),
      _publicSubscriptions,
    );
    _bind(firebase.watchMenuItems(), (items) {
      _replace(menuItems, items);
      _recalculateMenuRatings();
    }, _publicSubscriptions);
    _bind(
      firebase.watchPromotions(),
      (items) => _replace(promotions, items),
      _publicSubscriptions,
    );
    _bind(firebase.watchReviews(), (items) {
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _replace(reviews, items);
      _recalculateMenuRatings();
    }, _publicSubscriptions);
  }

  Future<void> _activateUser(RusticUser user) async {
    await _cancelSubscriptions(_publicSubscriptions);
    await _cancelSubscriptions(_privateSubscriptions);
    currentUser = user;
    tables.clear();
    bookings.clear();
    orders.clear();
    cart.clear();
    favorites.clear();

    final firebase = _firebase;
    if (firebase == null) return;
    _subscribePublicData(firebase);
    _bind(
      firebase.watchTables(),
      (items) => _replace(tables, items),
      _privateSubscriptions,
    );
    _bind(firebase.watchBookings(user), (items) {
      items.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      _replace(bookings, items);
    }, _privateSubscriptions);
    _bind(firebase.watchOrders(user), (items) {
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _replace(orders, items);
    }, _privateSubscriptions);
    _bind(firebase.watchFavorites(user.uid), (items) {
      favorites
        ..clear()
        ..addAll(items);
    }, _privateSubscriptions);
    _bind(firebase.watchCart(user.uid), (items) {
      cart
        ..clear()
        ..addAll(items);
    }, _privateSubscriptions);
    notifyListeners();
  }

  void _bind<T>(
    Stream<T> stream,
    void Function(T value) onData,
    List<StreamSubscription<dynamic>> subscriptions,
  ) {
    subscriptions.add(
      stream.listen(
        (value) {
          onData(value);
          notifyListeners();
        },
        onError: (Object exception, StackTrace stackTrace) {
          _recordError(exception);
        },
      ),
    );
  }

  static void _replace<T>(List<T> target, List<T> items) {
    target
      ..clear()
      ..addAll(items);
  }

  void _recalculateMenuRatings() {
    for (var index = 0; index < menuItems.length; index++) {
      final item = menuItems[index];
      final itemReviews = reviews
          .where(
            (review) =>
                review.type == 'food' &&
                review.targetId == item.id &&
                review.status != 'hidden',
          )
          .toList();
      if (itemReviews.isEmpty) continue;
      final average =
          itemReviews.fold<int>(0, (total, review) => total + review.rating) /
          itemReviews.length;
      menuItems[index] = item.copyWith(
        rating: double.parse(average.toStringAsFixed(1)),
        totalReviews: itemReviews.length,
      );
    }
  }

  Future<void> _cancelSubscriptions(
    List<StreamSubscription<dynamic>> subscriptions,
  ) async {
    final pending = subscriptions.map((subscription) => subscription.cancel());
    subscriptions.clear();
    await Future.wait(pending);
  }

  void _recordError(Object exception) {
    error = _friendlyError(exception);
    loading = false;
    notifyListeners();
  }

  static String _friendlyError(Object exception) {
    if (exception is FirebaseAuthException) {
      return switch (exception.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Incorrect email or password.',
        'email-already-in-use' => 'This email is already registered.',
        'weak-password' => 'Please choose a stronger password.',
        'invalid-email' => 'Please enter a valid email address.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'network-request-failed' => 'Unable to connect. Check your network.',
        _ => exception.message ?? 'Authentication failed.',
      };
    }
    return exception.toString().replaceFirst('Bad state: ', '');
  }

  Future<void> signIn({required String email, required String password}) async {
    final firebase = _firebase;
    if (firebase == null) {
      loginAsCustomer();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final user = await firebase.signIn(email, password);
      await _activateUser(user);
    } catch (exception) {
      _recordError(exception);
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final firebase = _firebase;
    if (firebase == null) return;
    error = null;
    try {
      await firebase.sendPasswordResetEmail(email);
    } catch (exception) {
      _recordError(exception);
      rethrow;
    }
  }

  Future<void> retryPublicData() async {
    final firebase = _firebase;
    if (firebase == null) return;
    loading = true;
    error = null;
    notifyListeners();
    await _cancelSubscriptions(_publicSubscriptions);
    _subscribePublicData(firebase);
    loading = false;
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final firebase = _firebase;
    if (firebase == null) {
      loginAsCustomer();
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final user = await firebase.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      await _activateUser(user);
    } catch (exception) {
      _recordError(exception);
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void loginAsCustomer() {
    if (usesFirebase) return;
    currentUser = MockData.currentUser;
    notifyListeners();
  }

  void loginAsAdmin() {
    if (usesFirebase) return;
    currentUser = MockData.adminUser;
    notifyListeners();
  }

  Future<void> logout() async {
    currentUser = null;
    categories.clear();
    menuItems.clear();
    promotions.clear();
    reviews.clear();
    bookings.clear();
    orders.clear();
    tables.clear();
    cart.clear();
    favorites.clear();
    await _cancelSubscriptions(_publicSubscriptions);
    await _cancelSubscriptions(_privateSubscriptions);
    notifyListeners();
    try {
      await _firebase?.signOut();
    } catch (exception) {
      _recordError(exception);
    }
  }

  List<MenuItemModel2> itemsByCategory(String categoryId, String search) {
    final query = search.trim().toLowerCase();
    return menuItems.where((item) {
      final matchCategory =
          categoryId == 'all' || item.categoryId == categoryId;
      final matchSearch =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
      return item.isActive && matchCategory && matchSearch;
    }).toList();
  }

  MenuItemModel2? get signature =>
      menuItems.where((item) => item.isSignature).firstOrNull;
  List<MenuItemModel2> get recommended =>
      menuItems.where((item) => item.isRecommended && item.isActive).toList();
  List<BookingModel2> get myBookings =>
      bookings.where((booking) => booking.userId == currentUser?.uid).toList();
  List<OrderModel2> get myOrders =>
      orders.where((order) => order.userId == currentUser?.uid).toList();
  List<BookingModel2> get pendingBookings =>
      bookings.where((booking) => booking.status == 'pending').toList();
  List<RestaurantTableModel2> get activeTables =>
      tables.where((table) => table.isActive).toList();

  String get currentMealKey {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'morning';
    if (hour < 16) return 'lunch';
    return 'dinner';
  }

  String get currentMealLabel => switch (currentMealKey) {
    'morning' => 'Morning Recommendations',
    'lunch' => 'Lunch Recommendations',
    _ => 'Dinner Recommendations',
  };

  List<MenuItemModel2> get smartRecommendations {
    final tagged = menuItems
        .where(
          (item) =>
              item.isActive &&
              item.isAvailable &&
              item.tags.contains(currentMealKey),
        )
        .toList();
    if (tagged.isNotEmpty) return tagged;
    return recommended.where((item) => item.isAvailable).toList();
  }

  double get cartSubtotal =>
      cart.values.fold(0, (total, item) => total + item.lineTotal);
  double get cartDiscount => cartSubtotal >= 500000 ? cartSubtotal * .1 : 0;
  double get cartTotal => cartSubtotal - cartDiscount;
  int get cartCount =>
      cart.values.fold(0, (total, item) => total + item.quantity);

  double get todayRevenue => orders
      .where(
        (order) =>
            order.status == 'completed' &&
            _isToday(order.completedAt ?? order.createdAt),
      )
      .fold(0, (total, order) => total + order.totalAmount);
  int get todayBookings =>
      bookings.where((booking) => _isToday(booking.bookingDate)).length;
  double get occupancyRate {
    final active = activeTables.length;
    if (active == 0) return 0;
    return activeTables.where((table) => table.status == 'occupied').length /
        active;
  }

  void toggleFavorite(String itemId) {
    final user = currentUser;
    if (user == null) return;
    final isRemoving = favorites.contains(itemId);
    if (isRemoving) {
      favorites.remove(itemId);
    } else {
      favorites.add(itemId);
    }
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(
        isRemoving
            ? firebase.deleteFavorite(user.uid, itemId)
            : firebase.saveFavorite(user.uid, itemId),
      );
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    String? avatarUrl,
  }) async {
    final user = currentUser;
    if (user == null) return;
    try {
      var resolvedAvatar = avatarUrl ?? user.avatarUrl;
      final firebase = _firebase;
      if (firebase != null &&
          resolvedAvatar.isNotEmpty &&
          !resolvedAvatar.startsWith('http://') &&
          !resolvedAvatar.startsWith('https://')) {
        resolvedAvatar = await firebase.uploadAvatar(
          File(resolvedAvatar),
          user.uid,
        );
      }
      final updated = user.copyWith(
        fullName: fullName,
        phone: phone,
        avatarUrl: resolvedAvatar,
        updatedAt: DateTime.now(),
      );
      currentUser = updated;
      notifyListeners();
      if (firebase != null) await firebase.saveUser(updated);
    } catch (exception) {
      _recordError(exception);
      rethrow;
    }
  }

  bool addToCart(MenuItemModel2 item) {
    final user = currentUser;
    if (user == null || !item.isAvailable || !item.isActive) return false;
    final existing = cart[item.id];
    final updated = CartItemModel(
      itemId: item.id,
      name: item.name,
      price: item.price,
      quantity: (existing?.quantity ?? 0) + 1,
      imageUrl: item.imageUrl,
      addedAt: DateTime.now(),
    );
    cart[item.id] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(firebase.saveCartItem(user.uid, updated));
    }
    return true;
  }

  void decreaseCart(String itemId) {
    final user = currentUser;
    final existing = cart[itemId];
    if (user == null || existing == null) return;
    final firebase = _firebase;
    if (existing.quantity <= 1) {
      cart.remove(itemId);
      if (firebase != null) {
        _persist(firebase.deleteCartItem(user.uid, itemId));
      }
    } else {
      final updated = existing.copyWith(quantity: existing.quantity - 1);
      cart[itemId] = updated;
      if (firebase != null) {
        _persist(firebase.saveCartItem(user.uid, updated));
      }
    }
    notifyListeners();
  }

  void clearCart() {
    final user = currentUser;
    if (user == null) return;
    cart.clear();
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.clearCart(user.uid));
  }

  OrderModel2 checkout() {
    final user = currentUser;
    if (user == null) throw StateError('Sign in before placing an order.');
    final order = OrderModel2(
      id: 'order-${DateTime.now().millisecondsSinceEpoch}',
      userId: user.uid,
      items: cart.values.toList(),
      subtotal: cartSubtotal,
      discount: cartDiscount,
      totalAmount: cartTotal,
      status: 'pending',
      paymentStatus: 'unpaid',
      createdAt: DateTime.now(),
    );
    orders.insert(0, order);
    cart.clear();
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(firebase.saveOrderAndClearCart(order, user.uid));
    }
    return order;
  }

  bool isPromotionActive(PromotionModel promotion) {
    final now = DateTime.now();
    return promotion.isActive &&
        !now.isBefore(promotion.startTime) &&
        !now.isAfter(promotion.endTime);
  }

  List<MenuItemModel2> promotionItems(PromotionModel promotion) {
    if (!isPromotionActive(promotion)) return const [];
    final title = promotion.title.toLowerCase();
    final items = menuItems.where((item) {
      if (!item.isActive || !item.isAvailable) return false;
      if (promotion.iconType == 'cake' || title.contains('dessert')) {
        return item.categoryId == 'dessert';
      }
      if (title.contains('happy hour') || title.contains('cocktail')) {
        return item.categoryId == 'drink';
      }
      return item.categoryId == 'combo' || item.tags.contains('promo');
    }).toList();
    return items.isNotEmpty ? items : smartRecommendations.take(2).toList();
  }

  OrderModel2? orderPromotion(PromotionModel promotion) {
    final user = currentUser;
    if (user == null) return null;
    final items = promotionItems(promotion)
        .map(
          (item) => CartItemModel(
            itemId: item.id,
            name: item.name,
            price: item.price,
            quantity: 1,
            imageUrl: item.imageUrl,
            addedAt: DateTime.now(),
          ),
        )
        .toList();
    if (items.isEmpty) return null;
    final subtotal = items.fold<double>(
      0,
      (total, item) => total + item.lineTotal,
    );
    final discount = promotion.discountType == 'percent'
        ? subtotal * promotion.discountValue / 100
        : promotion.discountValue.clamp(0, subtotal).toDouble();
    final order = OrderModel2(
      id: 'promo-order-${DateTime.now().millisecondsSinceEpoch}',
      userId: user.uid,
      items: items,
      subtotal: subtotal,
      discount: discount,
      totalAmount: subtotal - discount,
      status: 'pending',
      paymentStatus: 'unpaid',
      createdAt: DateTime.now(),
    );
    orders.insert(0, order);
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveOrder(order));
    return order;
  }

  List<RestaurantTableModel2> availableTablesFor(int guests) => activeTables
      .where((table) => table.status == 'available' && table.capacity >= guests)
      .toList();

  String tableNameById(String tableId) =>
      tables.where((table) => table.id == tableId).firstOrNull?.tableName ??
      (tableId.isEmpty ? 'Waiting for table assignment' : tableId);

  BookingModel2 createBooking({
    required DateTime date,
    required String time,
    required int guests,
    required String tableId,
    String note = '',
    bool includeCart = false,
  }) {
    final user = currentUser;
    if (user == null) throw StateError('Sign in before making a reservation.');
    final items = includeCart ? cart.values.toList() : <CartItemModel>[];
    final booking = BookingModel2(
      id: 'booking-${DateTime.now().millisecondsSinceEpoch}',
      userId: user.uid,
      customerName: user.fullName,
      customerPhone: user.phone,
      tableId: tableId,
      numberOfGuests: guests,
      bookingDate: date,
      bookingTime: time,
      note: note,
      status: 'pending',
      preOrderItems: items,
      totalPreOrderAmount: items.fold(
        0,
        (total, item) => total + item.lineTotal,
      ),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    bookings.insert(0, booking);
    if (includeCart) cart.clear();
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(firebase.saveBooking(booking));
      if (includeCart) _persist(firebase.clearCart(user.uid));
    }
    return booking;
  }

  void updateBookingStatus(BookingModel2 booking, String status) {
    final index = bookings.indexWhere((item) => item.id == booking.id);
    if (index == -1) return;
    final updatedBooking = booking.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    bookings[index] = updatedBooking;

    RestaurantTableModel2? updatedTable;
    final tableIndex = tables.indexWhere(
      (table) => table.id == booking.tableId,
    );
    if (tableIndex != -1) {
      final tableStatus = status == 'confirmed'
          ? 'reserved'
          : status == 'declined' || status == 'cancelled'
          ? 'available'
          : null;
      if (tableStatus != null) {
        updatedTable = tables[tableIndex].copyWith(status: tableStatus);
        tables[tableIndex] = updatedTable;
      }
    }
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(
        firebase.updateBookingAndTable(
          booking: updatedBooking,
          table: updatedTable,
        ),
      );
    }
  }

  void assignBookingTable(BookingModel2 booking, String tableId) {
    final index = bookings.indexWhere((item) => item.id == booking.id);
    if (index == -1) return;
    final updated = booking.copyWith(
      tableId: tableId,
      updatedAt: DateTime.now(),
    );
    bookings[index] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveBooking(updated));
  }

  void updateTableStatus(String tableId, String status) {
    final index = tables.indexWhere((table) => table.id == tableId);
    if (index == -1) return;
    final updated = tables[index].copyWith(status: status);
    tables[index] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveTable(updated));
  }

  Future<void> upsertMenuItem(
    MenuItemModel2 item, {
    String? localImagePath,
  }) async {
    try {
      var updated = item.copyWith(updatedAt: DateTime.now());
      final firebase = _firebase;
      if (firebase != null && localImagePath?.isNotEmpty == true) {
        final imageUrl = await firebase.uploadMenuImage(
          File(localImagePath!),
          item.id,
        );
        updated = updated.copyWith(imageUrl: imageUrl);
      }
      final index = menuItems.indexWhere((existing) => existing.id == item.id);
      if (index == -1) {
        menuItems.insert(0, updated);
      } else {
        menuItems[index] = updated;
      }
      notifyListeners();
      if (firebase != null) await firebase.saveMenuItem(updated);
    } catch (exception) {
      _recordError(exception);
      rethrow;
    }
  }

  void softDeleteMenuItem(String itemId) {
    final index = menuItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;
    final updated = menuItems[index].copyWith(
      isActive: false,
      updatedAt: DateTime.now(),
    );
    menuItems[index] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveMenuItem(updated));
  }

  void toggleMenuAvailability(String itemId) {
    final index = menuItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;
    final updated = menuItems[index].copyWith(
      isAvailable: !menuItems[index].isAvailable,
      updatedAt: DateTime.now(),
    );
    menuItems[index] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveMenuItem(updated));
  }

  void upsertTable(RestaurantTableModel2 table) {
    final index = tables.indexWhere((existing) => existing.id == table.id);
    if (index == -1) {
      tables.add(table);
    } else {
      tables[index] = table;
    }
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveTable(table));
  }

  static bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool canReviewItem(String itemId) {
    final user = currentUser;
    if (user == null) return false;
    return orders.any(
      (order) =>
          order.userId == user.uid &&
          order.status == 'completed' &&
          order.items.any((item) => item.itemId == itemId),
    );
  }

  bool canReviewRestaurant() {
    final user = currentUser;
    if (user == null) return false;
    final hasEligibleVisit =
        orders.any(
          (order) => order.userId == user.uid && order.status == 'completed',
        ) ||
        bookings.any(
          (booking) =>
              booking.userId == user.uid &&
              (booking.status == 'confirmed' || booking.status == 'completed'),
        );
    final alreadyReviewed = reviews.any(
      (review) => review.userId == user.uid && review.type == 'restaurant',
    );
    return hasEligibleVisit && !alreadyReviewed;
  }

  void submitReview({
    required String type,
    String? targetId,
    required int rating,
    required String comment,
  }) {
    final user = currentUser;
    if (user == null) return;
    final review = ReviewModel(
      id: 'review-${DateTime.now().millisecondsSinceEpoch}',
      userId: user.uid,
      userName: user.fullName,
      userAvatarUrl: user.avatarUrl,
      type: type,
      targetId: targetId,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
    reviews.insert(0, review);

    MenuItemModel2? updatedItem;
    if (type == 'food' && targetId != null) {
      final index = menuItems.indexWhere((item) => item.id == targetId);
      if (index != -1) {
        final itemReviews = reviews
            .where(
              (item) =>
                  item.type == 'food' &&
                  item.targetId == targetId &&
                  item.status != 'hidden',
            )
            .toList();
        final average =
            itemReviews.fold<int>(0, (total, item) => total + item.rating) /
            itemReviews.length;
        updatedItem = menuItems[index].copyWith(
          rating: double.parse(average.toStringAsFixed(1)),
          totalReviews: itemReviews.length,
          updatedAt: DateTime.now(),
        );
        menuItems[index] = updatedItem;
      }
    }
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) {
      _persist(firebase.saveReview(review));
    }
  }

  void deleteReview(String reviewId) {
    if (!isAdmin) return;
    reviews.removeWhere((review) => review.id == reviewId);
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.deleteReview(reviewId));
  }

  void updateReviewStatus(String reviewId, String status) {
    if (!isAdmin) return;
    final index = reviews.indexWhere((review) => review.id == reviewId);
    if (index == -1) return;
    final updated = reviews[index].copyWith(status: status);
    reviews[index] = updated;
    notifyListeners();
    final firebase = _firebase;
    if (firebase != null) _persist(firebase.saveReview(updated));
  }

  Future<void> seedDemoData() async {
    final firebase = _firebase;
    if (firebase == null || !isAdmin) return;
    try {
      await firebase.seedData(
        seedOwner: currentUser!,
        categories: MockData.categories,
        menuItems: MockData.menuItems,
        promotions: MockData.promotions,
        tables: MockData.tables,
        bookings: MockData.bookings,
        orders: MockData.orders,
        reviews: MockData.reviews,
      );
    } catch (exception) {
      _recordError(exception);
      rethrow;
    }
  }

  void _persist(Future<void> operation) {
    unawaited(
      operation.catchError((Object exception) {
        _recordError(exception);
      }),
    );
  }

  @override
  void dispose() {
    for (final subscription in _publicSubscriptions) {
      unawaited(subscription.cancel());
    }
    for (final subscription in _privateSubscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
