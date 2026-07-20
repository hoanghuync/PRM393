# Rustic Kitchen Flutter App

Rustic Kitchen is a Flutter + Firebase restaurant mobile app with two roles:

- Customer: browse menu, favorite items, add to cart, checkout orders, reserve tables, pre-order dishes, view booking/order history.
- Admin/Staff: dashboard metrics, manage menu items, upload food images, confirm/decline reservations, update table/floor status, CRUD tables.

## Tech Stack

- Flutter stable / Dart null safety
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Provider state management
- GoRouter navigation
- Google Fonts
- Cached Network Image
- Intl
- Image Picker

## Setup

1. Create a Firebase project.
2. Enable Authentication with Email/Password.
3. Enable Cloud Firestore and Firebase Storage.
4. Run FlutterFire CLI if you need to regenerate platform config:

```bash
flutterfire configure
```

5. Install packages:

```bash
flutter pub get
```

On Windows, enable Developer Mode if Flutter reports symlink support is required:

```powershell
start ms-settings:developers
```

6. Deploy security rules:

```bash
firebase deploy --only firestore:rules,storage
```

7. Run app:

```bash
flutter run
```

### Windows: system drive is full

Flutter writes compiler files to the Windows temporary directory, which is
normally on drive `C:`. If it fails with `OS Error: There is not enough space
on the disk (errno = 112)`, free some space on `C:` or run Flutter through the
included PowerShell wrapper. The wrapper keeps temporary compiler files in the
project's ignored `.flutter_tmp` directory instead:

```powershell
.\tool\flutter_with_local_temp.ps1 pub get
.\tool\flutter_with_local_temp.ps1 run -d chrome
```

The wrapper accepts normal Flutter arguments, for example:

```powershell
.\tool\flutter_with_local_temp.ps1 analyze
.\tool\flutter_with_local_temp.ps1 test
```

## Authentication and Data Source

The runtime app uses Firebase as its primary data source:

- Firebase Authentication handles email/password registration and sign-in.
- The signed-in user's role comes from `users/{uid}` in Firestore.
- Firestore snapshot streams keep menu items, promotions, tables, bookings,
  orders, reviews, favorites, and cart data synchronized in real time.
- Firebase Storage stores customer avatars and menu-item images.
- Mock data is loaded only by tests that create `AppState(useFirebase: false)`.

To create a real admin account:

1. Register/login with Firebase Auth.
2. Create or update `users/{uid}` in Firestore:

```json
{
  "fullName": "Rustic Admin",
  "email": "admin@rustic.dev",
  "phone": "0909990000",
  "avatarUrl": "",
  "role": "admin",
  "membershipLevel": "Staff",
  "points": 0,
  "createdAt": "server timestamp",
  "updatedAt": "server timestamp"
}
```

## Firestore Collections

The app is designed for these collections:

- `users/{uid}`
- `categories/{categoryId}`
- `menu_items/{itemId}`
- `promotions/{promotionId}`
- `tables/{tableId}`
- `bookings/{bookingId}`
- `orders/{orderId}`
- `users/{uid}/favorites/{itemId}`
- `users/{uid}/cart/{cartItemId}`
- `reviews/{reviewId}`

## Seed Data

Mock data lives in:

- `lib/core/constants/mock_data.dart`

Firebase seed helpers live in:

- `lib/services/firebase_service.dart`

After signing in as an admin, call `AppState.seedDemoData()` once from a
temporary development action to populate categories, menu items, promotions,
tables, and reviews. Remove the temporary action after seeding to avoid
accidental production writes.

Deploy the repository rules before using the app:

```bash
firebase deploy --only firestore:rules,storage
```

## Main Structure

```text
lib/
  main.dart
  app.dart
  core/
    constants/
    theme/
    utils/
    widgets/
  models/
  services/
  providers/
  repositories/
  screens/
    auth/
    customer/
    admin/
  routes/
```

## Verification

```bash
dart analyze lib test
flutter test test/widget_test.dart
```

The analyzer exits successfully with no errors or warnings. The widget and
business-rule test suite passes.
