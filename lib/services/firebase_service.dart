import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/rustic_models.dart';

class FirebaseService {
  FirebaseService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : auth = auth ?? FirebaseAuth.instance,
       firestore = firestore ?? FirebaseFirestore.instance,
       storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  User? get authenticatedUser => auth.currentUser;

  Future<RusticUser?> loadAuthenticatedUser() async {
    final firebaseUser =
        authenticatedUser ?? await auth.authStateChanges().first;
    if (firebaseUser == null) return null;
    return userProfile(firebaseUser.uid);
  }

  Future<RusticUser?> userProfile(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    final data = doc.data();
    return data == null ? null : RusticUser.fromMap(doc.id, data);
  }

  Future<RusticUser> signIn(String email, String password) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = await userProfile(credential.user!.uid);
    if (user == null) {
      await auth.signOut();
      throw StateError('This account does not have a Firestore user profile.');
    }
    return user;
  }

  Future<RusticUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final now = DateTime.now();
    final user = RusticUser(
      uid: credential.user!.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: 'customer',
      createdAt: now,
      updatedAt: now,
    );
    await saveUser(user);
    return user;
  }

  Future<void> signOut() => auth.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      auth.sendPasswordResetEmail(email: email.trim());

  Stream<List<CategoryModel>> watchCategories() => _watchCollection(
    firestore.collection('categories').orderBy('sortOrder'),
    CategoryModel.fromMap,
  );

  Stream<List<MenuItemModel2>> watchMenuItems() => _watchCollection(
    firestore.collection('menu_items').where('isActive', isEqualTo: true),
    MenuItemModel2.fromMap,
  );

  Stream<List<PromotionModel>> watchPromotions() => _watchCollection(
    firestore.collection('promotions').where('isActive', isEqualTo: true),
    PromotionModel.fromMap,
  );

  Stream<List<RestaurantTableModel2>> watchTables() => _watchCollection(
    firestore.collection('tables').where('isActive', isEqualTo: true),
    RestaurantTableModel2.fromMap,
  );

  Stream<List<BookingModel2>> watchBookings(RusticUser user) {
    Query<Map<String, dynamic>> query = firestore.collection('bookings');
    if (!user.isAdmin) {
      query = query.where('userId', isEqualTo: user.uid);
    }
    return _watchCollection(query, BookingModel2.fromMap);
  }

  Stream<List<OrderModel2>> watchOrders(RusticUser user) {
    Query<Map<String, dynamic>> query = firestore.collection('orders');
    if (!user.isAdmin) {
      query = query.where('userId', isEqualTo: user.uid);
    }
    return _watchCollection(query, OrderModel2.fromMap);
  }

  Stream<List<ReviewModel>> watchReviews() =>
      _watchCollection(firestore.collection('reviews'), ReviewModel.fromMap);

  Stream<Set<String>> watchFavorites(String uid) => firestore
      .collection('users')
      .doc(uid)
      .collection('favorites')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  Stream<Map<String, CartItemModel>> watchCart(String uid) => firestore
      .collection('users')
      .doc(uid)
      .collection('cart')
      .snapshots()
      .map(
        (snapshot) => {
          for (final doc in snapshot.docs)
            doc.id: CartItemModel.fromMap(doc.id, doc.data()),
        },
      );

  Stream<List<T>> _watchCollection<T>(
    Query<Map<String, dynamic>> query,
    T Function(String id, Map<String, dynamic> data) fromMap,
  ) => query.snapshots().map(
    (snapshot) =>
        snapshot.docs.map((doc) => fromMap(doc.id, doc.data())).toList(),
  );

  Future<void> saveUser(RusticUser user) => firestore
      .collection('users')
      .doc(user.uid)
      .set(user.toMap(), SetOptions(merge: true));

  Future<void> saveFavorite(String uid, String itemId) => firestore
      .collection('users')
      .doc(uid)
      .collection('favorites')
      .doc(itemId)
      .set({'updatedAt': FieldValue.serverTimestamp()});

  Future<void> deleteFavorite(String uid, String itemId) => firestore
      .collection('users')
      .doc(uid)
      .collection('favorites')
      .doc(itemId)
      .delete();

  Future<void> saveCartItem(String uid, CartItemModel item) => firestore
      .collection('users')
      .doc(uid)
      .collection('cart')
      .doc(item.itemId)
      .set(item.toMap());

  Future<void> deleteCartItem(String uid, String itemId) => firestore
      .collection('users')
      .doc(uid)
      .collection('cart')
      .doc(itemId)
      .delete();

  Future<void> clearCart(String uid) async {
    final snapshot = await firestore
        .collection('users')
        .doc(uid)
        .collection('cart')
        .get();
    final batch = firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> saveBooking(BookingModel2 booking) => firestore
      .collection('bookings')
      .doc(booking.id)
      .set(booking.toMap(), SetOptions(merge: true));

  Future<void> saveOrder(OrderModel2 order) => firestore
      .collection('orders')
      .doc(order.id)
      .set(order.toMap(), SetOptions(merge: true));

  Future<void> saveOrderAndClearCart(OrderModel2 order, String uid) async {
    final cartSnapshot = await firestore
        .collection('users')
        .doc(uid)
        .collection('cart')
        .get();
    final batch = firestore.batch();
    batch.set(
      firestore.collection('orders').doc(order.id),
      order.toMap(),
      SetOptions(merge: true),
    );
    for (final doc in cartSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> saveReview(ReviewModel review) =>
      firestore.collection('reviews').doc(review.id).set(review.toMap());

  Future<void> deleteReview(String reviewId) =>
      firestore.collection('reviews').doc(reviewId).delete();

  Future<void> saveMenuItem(MenuItemModel2 item) => firestore
      .collection('menu_items')
      .doc(item.id)
      .set(item.toMap(), SetOptions(merge: true));

  Future<void> saveTable(RestaurantTableModel2 table) => firestore
      .collection('tables')
      .doc(table.id)
      .set(table.toMap(), SetOptions(merge: true));

  Future<void> updateBookingAndTable({
    required BookingModel2 booking,
    RestaurantTableModel2? table,
  }) async {
    final batch = firestore.batch();
    batch.set(
      firestore.collection('bookings').doc(booking.id),
      booking.toMap(),
      SetOptions(merge: true),
    );
    if (table != null) {
      batch.set(
        firestore.collection('tables').doc(table.id),
        table.toMap(),
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<String> uploadMenuImage(File file, String itemId) async {
    final ref = storage.ref(
      'menu_items/$itemId-${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<String> uploadAvatar(File file, String userId) async {
    final ref = storage.ref(
      'avatars/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  Future<void> seedData({
    required RusticUser seedOwner,
    required List<CategoryModel> categories,
    required List<MenuItemModel2> menuItems,
    required List<PromotionModel> promotions,
    required List<RestaurantTableModel2> tables,
    required List<BookingModel2> bookings,
    required List<OrderModel2> orders,
    List<ReviewModel> reviews = const [],
  }) async {
    final batch = firestore.batch();
    for (final category in categories) {
      batch.set(
        firestore.collection('categories').doc(category.id),
        category.toMap(),
        SetOptions(merge: true),
      );
    }
    for (final item in menuItems) {
      batch.set(
        firestore.collection('menu_items').doc(item.id),
        item.toMap(),
        SetOptions(merge: true),
      );
    }
    for (final promotion in promotions) {
      batch.set(
        firestore.collection('promotions').doc(promotion.id),
        promotion.toMap(),
        SetOptions(merge: true),
      );
    }
    for (final table in tables) {
      batch.set(
        firestore.collection('tables').doc(table.id),
        table.toMap(),
        SetOptions(merge: true),
      );
    }
    for (final review in reviews) {
      batch.set(
        firestore.collection('reviews').doc(review.id),
        review.toMap(),
        SetOptions(merge: true),
      );
    }
    for (final booking in bookings) {
      final data = booking.toMap();
      if (booking.userId == 'demo-customer') {
        data
          ..['userId'] = seedOwner.uid
          ..['customerName'] = seedOwner.fullName
          ..['customerPhone'] = seedOwner.phone;
      }
      batch.set(
        firestore.collection('bookings').doc(booking.id),
        data,
        SetOptions(merge: true),
      );
    }
    for (final order in orders) {
      final data = order.toMap();
      if (order.userId == 'demo-customer') data['userId'] = seedOwner.uid;
      batch.set(
        firestore.collection('orders').doc(order.id),
        data,
        SetOptions(merge: true),
      );
    }
    for (final item in menuItems.take(4)) {
      batch.set(
        firestore
            .collection('users')
            .doc(seedOwner.uid)
            .collection('favorites')
            .doc(item.id),
        {'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    }
    for (final item in menuItems.take(3)) {
      batch.set(
        firestore
            .collection('users')
            .doc(seedOwner.uid)
            .collection('cart')
            .doc(item.id),
        CartItemModel(
          itemId: item.id,
          name: item.name,
          price: item.price,
          quantity: 1,
          imageUrl: item.imageUrl,
          addedAt: DateTime.now(),
        ).toMap(),
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }
}
