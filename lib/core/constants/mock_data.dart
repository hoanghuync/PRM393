import '../../models/rustic_models.dart';

class MockData {
  static final now = DateTime.now();

  static final currentUser = RusticUser(
    uid: 'demo-customer',
    fullName: 'Nguyen Van A',
    email: 'customer@rustic.dev',
    phone: '090 123 4567',
    avatarUrl:
        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80',
    role: 'customer',
    membershipLevel: 'Gold Member',
    points: 2500,
    createdAt: now,
    updatedAt: now,
  );
  static final adminUser = RusticUser(
    uid: 'demo-admin',
    fullName: 'Rustic Admin',
    email: 'admin@rustic.dev',
    phone: '090 999 0000',
    avatarUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
    role: 'admin',
    membershipLevel: 'Staff',
    points: 0,
    createdAt: now,
    updatedAt: now,
  );

  static final categories = <CategoryModel>[
    const CategoryModel(id: 'all', name: 'All', slug: 'all', sortOrder: 0),
    const CategoryModel(
      id: 'combo',
      name: 'Combo',
      slug: 'combo',
      sortOrder: 1,
    ),
    const CategoryModel(
      id: 'breakfast',
      name: 'Breakfast',
      slug: 'breakfast',
      sortOrder: 2,
    ),
    const CategoryModel(
      id: 'appetizer',
      name: 'Appetizers',
      slug: 'appetizer',
      sortOrder: 3,
    ),
    const CategoryModel(
      id: 'main',
      name: 'Main Courses',
      slug: 'main',
      sortOrder: 4,
    ),
    const CategoryModel(
      id: 'seafood',
      name: 'Seafood',
      slug: 'seafood',
      sortOrder: 5,
    ),
    const CategoryModel(
      id: 'pasta',
      name: 'Pasta',
      slug: 'pasta',
      sortOrder: 6,
    ),
    const CategoryModel(
      id: 'dessert',
      name: 'Desserts',
      slug: 'dessert',
      sortOrder: 7,
    ),
    const CategoryModel(
      id: 'drink',
      name: 'Drinks',
      slug: 'drink',
      sortOrder: 8,
    ),
  ];

  static final menuItems = <MenuItemModel2>[
    MenuItemModel2(
      id: 'risotto',
      name: 'Truffle Risotto',
      description:
          'A refined combination of black truffle and premium Parmesan cheese.',
      price: 420000,
      categoryId: 'main',
      imageUrl:
          'https://images.unsplash.com/photo-1476124369491-e7addf5db371?auto=format&fit=crop&w=900&q=80',
      rating: 4.9,
      totalReviews: 122,
      isSignature: true,
      isRecommended: true,
      tags: const ['signature', 'lunch', 'dinner'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'ribeye',
      name: 'Wood-Fired Ribeye',
      description: 'Wood-fired US ribeye served with a rich herb butter sauce.',
      price: 450000,
      categoryId: 'main',
      imageUrl:
          'https://images.unsplash.com/photo-1558030006-450675393462?auto=format&fit=crop&w=900&q=80',
      rating: 4.8,
      totalReviews: 98,
      isRecommended: true,
      tags: const ['steak', 'dinner'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'combo-fuji',
      name: 'Fuji Stone-Grilled Beef Combo',
      description:
          'Premium Fuji beef grilled on Himalayan salt stone, served with asparagus and mashed potatoes.',
      price: 549000,
      categoryId: 'combo',
      imageUrl:
          'https://images.unsplash.com/photo-1600891964092-4316c288032e?auto=format&fit=crop&w=900&q=80',
      rating: 4.8,
      totalReviews: 76,
      isRecommended: true,
      tags: const ['promo', 'dinner'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'pasta-seafood',
      name: 'Seafood Pasta with Tomato Sauce',
      description:
          'Handmade fresh pasta with seafood and an aromatic tomato herb sauce.',
      price: 285000,
      categoryId: 'pasta',
      imageUrl:
          'https://images.unsplash.com/photo-1551183053-bf91a1d81141?auto=format&fit=crop&w=900&q=80',
      rating: 4.5,
      totalReviews: 64,
      tags: const ['lunch'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'lava',
      name: 'Chocolate Lava Cake',
      description:
          'Warm baked chocolate cake with a molten center and natural vanilla ice cream.',
      price: 125000,
      categoryId: 'dessert',
      imageUrl:
          'https://images.unsplash.com/photo-1624353365286-3f8d62daad51?auto=format&fit=crop&w=900&q=80',
      rating: 4.7,
      totalReviews: 57,
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'fizz',
      name: 'Rosemary Citrus Fizz',
      description:
          'A refreshing mocktail with fresh rosemary, muddled orange, and sparkling soda.',
      price: 85000,
      categoryId: 'drink',
      imageUrl:
          'https://images.unsplash.com/photo-1544145945-f90425340c7e?auto=format&fit=crop&w=900&q=80',
      rating: 4.6,
      totalReviews: 31,
      tags: const ['morning', 'promo'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'salad',
      name: 'Fresh Garden Salad',
      description:
          'Mixed lettuce, cherry tomatoes, cucumber, and passion fruit dressing.',
      price: 120000,
      categoryId: 'main',
      imageUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=900&q=80',
      rating: 4.5,
      totalReviews: 42,
      tags: const ['morning', 'lunch'],
      createdAt: now,
      updatedAt: now,
    ),
    MenuItemModel2(
      id: 'wine',
      name: 'Cabernet Sauvignon Red Wine',
      description: 'A full-bodied wine that pairs beautifully with red meat.',
      price: 150000,
      categoryId: 'drink',
      imageUrl:
          'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?auto=format&fit=crop&w=900&q=80',
      rating: 4.8,
      totalReviews: 25,
      createdAt: now,
      updatedAt: now,
    ),
    ..._buildExtraMenuItems(),
  ];

  static List<MenuItemModel2> _buildExtraMenuItems() {
    const catalog =
        <
          ({
            String id,
            String name,
            String description,
            double price,
            String category,
            String image,
            List<String> tags,
          })
        >[
          (
            id: 'avocado-toast',
            name: 'Avocado Poached Egg Toast',
            description:
                'Sourdough toast, smashed avocado, poached eggs, and garden herbs.',
            price: 145000,
            category: 'breakfast',
            image:
                'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=900&q=80',
            tags: ['morning'],
          ),
          (
            id: 'berry-pancakes',
            name: 'Wild Berry Pancakes',
            description:
                'Fluffy pancakes with seasonal berries, maple syrup, and whipped cream.',
            price: 135000,
            category: 'breakfast',
            image:
                'https://images.unsplash.com/photo-1528207776546-365bb710ee93?auto=format&fit=crop&w=900&q=80',
            tags: ['morning', 'recommended'],
          ),
          (
            id: 'croissant-set',
            name: 'French Breakfast Set',
            description:
                'Butter croissant, seasonal fruit, yogurt, and freshly brewed coffee.',
            price: 165000,
            category: 'breakfast',
            image:
                'https://images.unsplash.com/photo-1530610476181-d83430b64dcd?auto=format&fit=crop&w=900&q=80',
            tags: ['morning', 'promo'],
          ),
          (
            id: 'bruschetta',
            name: 'Tomato Basil Bruschetta',
            description:
                'Grilled sourdough with heirloom tomatoes, basil, garlic, and olive oil.',
            price: 110000,
            category: 'appetizer',
            image:
                'https://images.unsplash.com/photo-1572695157366-5e585ab2b69f?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner'],
          ),
          (
            id: 'calamari',
            name: 'Crispy Calamari',
            description:
                'Lightly fried calamari served with lemon aioli and fresh herbs.',
            price: 185000,
            category: 'appetizer',
            image:
                'https://images.unsplash.com/photo-1599487488170-d11ec9c172f0?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner'],
          ),
          (
            id: 'pumpkin-soup',
            name: 'Roasted Pumpkin Soup',
            description:
                'Velvety pumpkin soup with toasted seeds and herb cream.',
            price: 105000,
            category: 'appetizer',
            image:
                'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=900&q=80',
            tags: ['morning', 'lunch'],
          ),
          (
            id: 'salmon',
            name: 'Pan-Seared Atlantic Salmon',
            description:
                'Crisp-skinned salmon, asparagus, potato puree, and lemon butter sauce.',
            price: 395000,
            category: 'seafood',
            image:
                'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner', 'recommended'],
          ),
          (
            id: 'garlic-prawns',
            name: 'Garlic Butter Prawns',
            description:
                'Tiger prawns sauteed with garlic butter, parsley, and grilled lemon.',
            price: 325000,
            category: 'seafood',
            image:
                'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?auto=format&fit=crop&w=900&q=80',
            tags: ['dinner'],
          ),
          (
            id: 'sea-bass',
            name: 'Herb-Crusted Sea Bass',
            description:
                'Sea bass fillet with herb crust, vegetables, and white wine sauce.',
            price: 365000,
            category: 'seafood',
            image:
                'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=900&q=80',
            tags: ['dinner', 'signature'],
          ),
          (
            id: 'duck-breast',
            name: 'Orange Glazed Duck Breast',
            description:
                'Roasted duck breast with orange reduction and seasonal vegetables.',
            price: 410000,
            category: 'main',
            image:
                'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=900&q=80',
            tags: ['dinner'],
          ),
          (
            id: 'chicken-herbs',
            name: 'Herb Roasted Chicken',
            description:
                'Free-range chicken with roasted vegetables and rosemary jus.',
            price: 275000,
            category: 'main',
            image:
                'https://images.unsplash.com/photo-1532550907401-a500c9a57435?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner'],
          ),
          (
            id: 'carbonara',
            name: 'Classic Carbonara',
            description:
                'Spaghetti with egg yolk, Pecorino, black pepper, and smoked bacon.',
            price: 245000,
            category: 'pasta',
            image:
                'https://images.unsplash.com/photo-1612874742237-6526221588e3?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner'],
          ),
          (
            id: 'mushroom-pasta',
            name: 'Wild Mushroom Tagliatelle',
            description:
                'Fresh tagliatelle with wild mushrooms, thyme, and Parmesan cream.',
            price: 255000,
            category: 'pasta',
            image:
                'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'vegetarian'],
          ),
          (
            id: 'tiramisu',
            name: 'Classic Tiramisu',
            description:
                'Espresso-soaked ladyfingers layered with mascarpone and cocoa.',
            price: 115000,
            category: 'dessert',
            image:
                'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?auto=format&fit=crop&w=900&q=80',
            tags: ['promo'],
          ),
          (
            id: 'cheesecake',
            name: 'Burnt Basque Cheesecake',
            description:
                'Caramelized cheesecake with a soft center and berry compote.',
            price: 125000,
            category: 'dessert',
            image:
                'https://images.unsplash.com/photo-1565958011703-44f9829ba187?auto=format&fit=crop&w=900&q=80',
            tags: ['recommended'],
          ),
          (
            id: 'cold-brew',
            name: 'Orange Cold Brew',
            description:
                'Slow-steeped coffee brightened with fresh orange and tonic.',
            price: 75000,
            category: 'drink',
            image:
                'https://images.unsplash.com/photo-1517701604599-bb29b565090c?auto=format&fit=crop&w=900&q=80',
            tags: ['morning'],
          ),
          (
            id: 'berry-tea',
            name: 'Forest Berry Iced Tea',
            description:
                'Black tea infused with mixed berries, citrus, and mint.',
            price: 70000,
            category: 'drink',
            image:
                'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=900&q=80',
            tags: ['morning', 'lunch', 'promo'],
          ),
          (
            id: 'family-combo',
            name: 'Rustic Family Feast',
            description:
                'Roasted chicken, pasta, garden salad, dessert, and drinks for four.',
            price: 890000,
            category: 'combo',
            image:
                'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?auto=format&fit=crop&w=900&q=80',
            tags: ['lunch', 'dinner', 'promo'],
          ),
        ];

    return [
      for (var index = 0; index < catalog.length; index++)
        MenuItemModel2(
          id: catalog[index].id,
          name: catalog[index].name,
          description: catalog[index].description,
          price: catalog[index].price,
          categoryId: catalog[index].category,
          imageUrl: catalog[index].image,
          rating: 4.4 + (index % 6) / 10,
          totalReviews: 18 + index * 7,
          isRecommended: catalog[index].tags.contains('recommended'),
          isSignature: catalog[index].tags.contains('signature'),
          tags: catalog[index].tags,
          createdAt: now.subtract(Duration(days: 30 - index)),
          updatedAt: now,
        ),
    ];
  }

  static final promotions = <PromotionModel>[
    PromotionModel(
      id: 'happy-hour',
      title: 'Happy Hour - 30% Off',
      description: 'Selected cocktails from 4:00 PM to 6:00 PM',
      discountType: 'percent',
      discountValue: 30,
      startTime: now,
      endTime: now.add(const Duration(days: 7)),
      iconType: 'martini',
    ),
    PromotionModel(
      id: 'birthday-dessert',
      title: 'Complimentary Dessert',
      description: 'For advance birthday reservations',
      discountType: 'fixed',
      discountValue: 125000,
      startTime: now,
      endTime: now.add(const Duration(days: 30)),
      iconType: 'cake',
    ),
    PromotionModel(
      id: 'weekday-lunch',
      title: 'Weekday Lunch - 15% Off',
      description: 'Save 15% on selected lunch dishes from Monday to Friday',
      discountType: 'percent',
      discountValue: 15,
      startTime: now.subtract(const Duration(days: 1)),
      endTime: now.add(const Duration(days: 45)),
      iconType: 'gift',
    ),
    PromotionModel(
      id: 'family-combo-deal',
      title: 'Family Combo Savings',
      description: 'Save 180,000 VND when ordering the Rustic Family Feast',
      discountType: 'fixed',
      discountValue: 180000,
      startTime: now,
      endTime: now.add(const Duration(days: 60)),
      iconType: 'gift',
    ),
    PromotionModel(
      id: 'morning-coffee',
      title: 'Morning Coffee Pairing',
      description:
          'Complimentary coffee with every breakfast set before 10:30 AM',
      discountType: 'fixed',
      discountValue: 75000,
      startTime: now,
      endTime: now.add(const Duration(days: 30)),
      iconType: 'coffee',
    ),
    PromotionModel(
      id: 'seafood-weekend',
      title: 'Seafood Weekend - 20% Off',
      description: 'Enjoy 20% off selected seafood dishes every weekend',
      discountType: 'percent',
      discountValue: 20,
      startTime: now,
      endTime: now.add(const Duration(days: 90)),
      iconType: 'gift',
    ),
  ];

  static final tables = <RestaurantTableModel2>[
    const RestaurantTableModel2(
      id: 't1',
      tableName: 'T1',
      capacity: 4,
      status: 'occupied',
      positionX: 70,
      positionY: 110,
    ),
    const RestaurantTableModel2(
      id: 't2',
      tableName: 'T2',
      capacity: 2,
      status: 'available',
      positionX: 150,
      positionY: 110,
    ),
    const RestaurantTableModel2(
      id: 't3',
      tableName: 'T3',
      capacity: 6,
      status: 'reserved',
      positionX: 250,
      positionY: 110,
      shape: 'rect',
    ),
    const RestaurantTableModel2(
      id: 't4',
      tableName: 'T4',
      capacity: 4,
      status: 'available',
      positionX: 70,
      positionY: 245,
      shape: 'rect',
    ),
    const RestaurantTableModel2(
      id: 't5',
      tableName: 'T5',
      capacity: 2,
      status: 'occupied',
      positionX: 180,
      positionY: 245,
      shape: 'rect',
    ),
    const RestaurantTableModel2(
      id: 't6',
      tableName: 'T6',
      capacity: 6,
      status: 'reserved',
      positionX: 150,
      positionY: 355,
    ),
    ...List.generate(12, (index) {
      final number = index + 7;
      final capacities = [2, 4, 4, 6, 2, 8];
      final statuses = ['available', 'available', 'reserved', 'occupied'];
      return RestaurantTableModel2(
        id: 't$number',
        tableName: 'T$number',
        capacity: capacities[index % capacities.length],
        area: index < 4
            ? 'Garden'
            : index < 8
            ? 'Main Dining'
            : 'Private Room',
        status: statuses[index % statuses.length],
        positionX: 70 + (index % 4) * 95,
        positionY: 470 + (index ~/ 4) * 120,
        shape: index.isEven ? 'circle' : 'rect',
      );
    }),
  ];

  static final bookings = <BookingModel2>[
    BookingModel2(
      id: 'b1',
      userId: 'demo-customer',
      customerName: 'Nguyen Van A',
      customerPhone: '090 123 4567',
      tableId: 't2',
      numberOfGuests: 2,
      bookingDate: now,
      bookingTime: '19:00',
      note: 'Window seat',
      status: 'confirmed',
      createdAt: now,
      updatedAt: now,
    ),
    BookingModel2(
      id: 'b2',
      userId: 'demo-customer',
      customerName: 'Nguyen Van A',
      customerPhone: '090 123 4567',
      tableId: 't4',
      numberOfGuests: 4,
      bookingDate: now.subtract(const Duration(days: 3)),
      bookingTime: '20:00',
      note: 'Private room',
      status: 'completed',
      createdAt: now,
      updatedAt: now,
    ),
    BookingModel2(
      id: 'b3',
      userId: 'guest',
      customerName: 'Eleanor Vance',
      customerPhone: '091 222 3333',
      tableId: 't1',
      numberOfGuests: 4,
      bookingDate: now,
      bookingTime: '19:30',
      note: '',
      status: 'pending',
      createdAt: now,
      updatedAt: now,
    ),
    BookingModel2(
      id: 'b4',
      userId: 'guest',
      customerName: 'Marcus Thorne',
      customerPhone: '091 555 7777',
      tableId: 't3',
      numberOfGuests: 2,
      bookingDate: now.add(const Duration(days: 1)),
      bookingTime: '20:00',
      note: 'VIP Guest',
      status: 'pending',
      createdAt: now,
      updatedAt: now,
    ),
    ...List.generate(16, (index) {
      const names = [
        'Alex Morgan',
        'Emma Wilson',
        'Daniel Lee',
        'Sophia Nguyen',
        'Oliver Tran',
        'Mia Pham',
        'Lucas Vo',
        'Grace Hoang',
      ];
      const times = [
        '07:30',
        '09:00',
        '11:30',
        '12:30',
        '18:00',
        '19:30',
        '20:30',
      ];
      const statuses = ['pending', 'confirmed', 'completed', 'cancelled'];
      final customerName = names[index % names.length];
      return BookingModel2(
        id: 'seed-booking-${index + 1}',
        userId: index % 5 == 0 ? 'demo-customer' : 'seed-guest-${index + 1}',
        customerName: customerName,
        customerPhone: '090 ${120 + index} ${4500 + index}',
        tableId: 't${index % 18 + 1}',
        numberOfGuests: 2 + index % 7,
        bookingDate: now.add(Duration(days: index - 7)),
        bookingTime: times[index % times.length],
        note: index % 4 == 0 ? 'Please prepare a quiet table.' : '',
        status: statuses[index % statuses.length],
        createdAt: now.subtract(Duration(days: 18 - index)),
        updatedAt: now,
      );
    }),
  ];

  static final orders = <OrderModel2>[
    OrderModel2(
      id: 'o1',
      userId: 'demo-customer',
      items: [
        CartItemModel(
          itemId: 'ribeye',
          name: 'Wood-Fired Ribeye',
          price: 450000,
          quantity: 1,
          imageUrl: menuItems[1].imageUrl,
          addedAt: now,
        ),
      ],
      subtotal: 450000,
      discount: 0,
      totalAmount: 450000,
      status: 'completed',
      paymentStatus: 'paid',
      createdAt: now,
      completedAt: now,
    ),
    OrderModel2(
      id: 'o2',
      userId: 'demo-customer',
      items: [
        CartItemModel(
          itemId: 'wine',
          name: 'Cabernet Sauvignon Red Wine',
          price: 150000,
          quantity: 1,
          imageUrl: menuItems[7].imageUrl,
          addedAt: now,
        ),
      ],
      subtotal: 150000,
      discount: 0,
      totalAmount: 150000,
      status: 'completed',
      paymentStatus: 'paid',
      createdAt: now,
      completedAt: now,
    ),
    ...List.generate(14, (index) {
      final firstItem = menuItems[index % menuItems.length];
      final secondItem = menuItems[(index + 5) % menuItems.length];
      final quantity = index % 3 + 1;
      final items = [
        CartItemModel(
          itemId: firstItem.id,
          name: firstItem.name,
          price: firstItem.price,
          quantity: quantity,
          imageUrl: firstItem.imageUrl,
          addedAt: now.subtract(Duration(days: index)),
        ),
        CartItemModel(
          itemId: secondItem.id,
          name: secondItem.name,
          price: secondItem.price,
          quantity: 1,
          imageUrl: secondItem.imageUrl,
          addedAt: now.subtract(Duration(days: index)),
        ),
      ];
      final subtotal = firstItem.price * quantity + secondItem.price;
      final discount = index % 4 == 0 ? subtotal * .1 : 0.0;
      final completed = index % 4 != 3;
      return OrderModel2(
        id: 'seed-order-${index + 1}',
        userId: index % 4 == 0 ? 'demo-customer' : 'seed-guest-${index + 1}',
        tableId: 't${index % 18 + 1}',
        items: items,
        subtotal: subtotal,
        discount: discount,
        totalAmount: subtotal - discount,
        status: completed ? 'completed' : 'pending',
        paymentStatus: completed ? 'paid' : 'unpaid',
        paymentMethod: index.isEven ? 'cash' : 'card',
        createdAt: now.subtract(Duration(days: index)),
        completedAt: completed ? now.subtract(Duration(days: index)) : null,
      );
    }),
  ];

  static final reviews = <ReviewModel>[
    ReviewModel(
      id: 'rev-1',
      userId: 'user-1',
      userName: 'Tran Minh Hoang',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
      type: 'food',
      targetId: 'risotto',
      rating: 5,
      comment:
          'The risotto was creamy and fragrant with a distinctive truffle aroma. The service was attentive.',
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    ReviewModel(
      id: 'rev-2',
      userId: 'user-2',
      userName: 'Le Thi Thu Thuy',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=150&q=80',
      type: 'food',
      targetId: 'risotto',
      rating: 4,
      comment:
          'The truffle flavor was wonderfully rich, though the risotto may feel a little heavy for some guests.',
      createdAt: now.subtract(const Duration(days: 4)),
    ),
    ReviewModel(
      id: 'rev-3',
      userId: 'user-3',
      userName: 'Pham Thanh Son',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?auto=format&fit=crop&w=150&q=80',
      type: 'food',
      targetId: 'ribeye',
      rating: 5,
      comment:
          'The steak was perfectly cooked, juicy, and pleasantly smoky. The herb sauce paired very well with it.',
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    ReviewModel(
      id: 'rev-4',
      userId: 'user-4',
      userName: 'Nguyen Bich Phuong',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=150&q=80',
      type: 'restaurant',
      targetId: null,
      rating: 5,
      comment:
          'The atmosphere was warm with an elegant rustic design. Service was professional and the food arrived quickly.',
      createdAt: now.subtract(const Duration(days: 3)),
    ),
    ReviewModel(
      id: 'rev-5',
      userId: 'user-5',
      userName: 'Do Van Nam',
      userAvatarUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=150&q=80',
      type: 'restaurant',
      targetId: null,
      rating: 4,
      comment:
          'The restaurant is beautifully decorated and the food is delicious. Weekends are busy, so booking ahead is recommended.',
      createdAt: now.subtract(const Duration(days: 5)),
    ),
    ...List.generate(20, (index) {
      const names = [
        'Ava Nguyen',
        'Noah Tran',
        'Lily Pham',
        'Ethan Le',
        'Chloe Vo',
        'James Hoang',
        'Isabella Do',
        'Henry Bui',
      ];
      const comments = [
        'Beautiful presentation, balanced seasoning, and attentive service.',
        'Fresh ingredients and a warm dining room made the meal memorable.',
        'The portion was generous and every component worked well together.',
        'Service was quick, friendly, and thoughtful throughout our visit.',
        'A polished dish with excellent texture and a clean finish.',
      ];
      final restaurantReview = index % 5 == 0;
      return ReviewModel(
        id: 'seed-review-${index + 1}',
        userId: 'seed-reviewer-${index + 1}',
        userName: names[index % names.length],
        userAvatarUrl: '',
        type: restaurantReview ? 'restaurant' : 'food',
        targetId: restaurantReview
            ? null
            : menuItems[index % menuItems.length].id,
        rating: 4 + index % 2,
        comment: comments[index % comments.length],
        createdAt: now.subtract(Duration(days: index + 1)),
      );
    }),
  ];
}
