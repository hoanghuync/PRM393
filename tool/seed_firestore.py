"""Idempotent Firestore seed for the TableNow Firebase project.

Run from Google Cloud Shell, which supplies the active Google OAuth token:
    python3 seed_firestore.py
"""

from __future__ import annotations

import datetime as dt
import json
import os
import subprocess
import urllib.error
import urllib.request


PROJECT_ID = "tablenow-a5e52"
DATABASE_ID = "(default)"
USER_ID = os.environ.get("SEED_USER_ID", "J0USwBHJuLawwwba11qR4S01obk2")
BASE = (
    f"https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/"
    f"databases/{DATABASE_ID}/documents"
)
DOCUMENT_ROOT = f"projects/{PROJECT_ID}/databases/{DATABASE_ID}/documents"
NOW = dt.datetime.now(dt.timezone.utc)


class Timestamp(str):
    pass


def timestamp(value: dt.datetime) -> Timestamp:
    return Timestamp(value.astimezone(dt.timezone.utc).isoformat().replace("+00:00", "Z"))


def firestore_value(value):
    if isinstance(value, Timestamp):
        return {"timestampValue": str(value)}
    if value is None:
        return {"nullValue": None}
    if isinstance(value, bool):
        return {"booleanValue": value}
    if isinstance(value, int):
        return {"integerValue": str(value)}
    if isinstance(value, float):
        return {"doubleValue": value}
    if isinstance(value, str):
        return {"stringValue": value}
    if isinstance(value, list):
        return {"arrayValue": {"values": [firestore_value(item) for item in value]}}
    if isinstance(value, dict):
        return {"mapValue": {"fields": encode_fields(value)}}
    raise TypeError(f"Unsupported Firestore value: {type(value)!r}")


def encode_fields(data: dict) -> dict:
    return {key: firestore_value(value) for key, value in data.items()}


def image(photo_id: str) -> str:
    return (
        f"https://images.unsplash.com/photo-{photo_id}"
        "?auto=format&fit=crop&w=900&q=80"
    )


categories = [
    ("all", "All"),
    ("combo", "Combo"),
    ("breakfast", "Breakfast"),
    ("appetizer", "Appetizers"),
    ("main", "Main Courses"),
    ("seafood", "Seafood"),
    ("pasta", "Pasta"),
    ("dessert", "Desserts"),
    ("drink", "Drinks"),
]

menu_catalog = [
    ("risotto", "Truffle Risotto", "Black truffle and premium Parmesan risotto.", 420000, "main", "1476124369491-e7addf5db371", ["signature", "lunch", "dinner"]),
    ("ribeye", "Wood-Fired Ribeye", "US ribeye with rich herb butter sauce.", 450000, "main", "1558030006-450675393462", ["recommended", "dinner"]),
    ("combo-fuji", "Fuji Stone-Grilled Beef Combo", "Premium grilled beef, asparagus, and mashed potatoes.", 549000, "combo", "1600891964092-4316c288032e", ["promo", "dinner"]),
    ("pasta-seafood", "Seafood Tomato Pasta", "Fresh pasta, seafood, and aromatic tomato herb sauce.", 285000, "pasta", "1551183053-bf91a1d81141", ["lunch"]),
    ("lava", "Chocolate Lava Cake", "Warm chocolate cake with a molten center and vanilla ice cream.", 125000, "dessert", "1624353365286-3f8d62daad51", ["promo"]),
    ("fizz", "Rosemary Citrus Fizz", "Rosemary, muddled orange, and sparkling soda.", 85000, "drink", "1544145945-f90425340c7e", ["morning", "promo"]),
    ("salad", "Fresh Garden Salad", "Mixed lettuce, tomatoes, cucumber, and passion fruit dressing.", 120000, "appetizer", "1512621776951-a57141f2eefd", ["morning", "lunch"]),
    ("wine", "Cabernet Sauvignon", "A full-bodied red wine for grilled meat.", 150000, "drink", "1510812431401-41d2bd2722f3", ["dinner"]),
    ("avocado-toast", "Avocado Poached Egg Toast", "Sourdough, avocado, poached eggs, and garden herbs.", 145000, "breakfast", "1525351484163-7529414344d8", ["morning"]),
    ("berry-pancakes", "Wild Berry Pancakes", "Fluffy pancakes, berries, maple syrup, and whipped cream.", 135000, "breakfast", "1528207776546-365bb710ee93", ["morning", "recommended"]),
    ("croissant-set", "French Breakfast Set", "Croissant, seasonal fruit, yogurt, and coffee.", 165000, "breakfast", "1530610476181-d83430b64dcd", ["morning", "promo"]),
    ("bruschetta", "Tomato Basil Bruschetta", "Grilled sourdough, tomatoes, basil, garlic, and olive oil.", 110000, "appetizer", "1572695157366-5e585ab2b69f", ["lunch", "dinner"]),
    ("calamari", "Crispy Calamari", "Lightly fried calamari with lemon aioli.", 185000, "appetizer", "1599487488170-d11ec9c172f0", ["lunch", "dinner"]),
    ("pumpkin-soup", "Roasted Pumpkin Soup", "Velvety pumpkin soup with toasted seeds and herb cream.", 105000, "appetizer", "1547592166-23ac45744acd", ["morning", "lunch"]),
    ("salmon", "Pan-Seared Atlantic Salmon", "Salmon, asparagus, potato puree, and lemon butter sauce.", 395000, "seafood", "1467003909585-2f8a72700288", ["lunch", "dinner", "recommended"]),
    ("garlic-prawns", "Garlic Butter Prawns", "Tiger prawns, garlic butter, parsley, and grilled lemon.", 325000, "seafood", "1565680018434-b513d5e5fd47", ["dinner"]),
    ("sea-bass", "Herb-Crusted Sea Bass", "Sea bass, seasonal vegetables, and white wine sauce.", 365000, "seafood", "1519708227418-c8fd9a32b7a2", ["dinner", "signature"]),
    ("duck-breast", "Orange Glazed Duck Breast", "Roasted duck breast, orange reduction, and vegetables.", 410000, "main", "1544025162-d76694265947", ["dinner"]),
    ("chicken-herbs", "Herb Roasted Chicken", "Free-range chicken, roasted vegetables, and rosemary jus.", 275000, "main", "1532550907401-a500c9a57435", ["lunch", "dinner"]),
    ("carbonara", "Classic Carbonara", "Spaghetti, egg yolk, Pecorino, pepper, and smoked bacon.", 245000, "pasta", "1612874742237-6526221588e3", ["lunch", "dinner"]),
    ("mushroom-pasta", "Wild Mushroom Tagliatelle", "Fresh pasta, wild mushrooms, thyme, and Parmesan cream.", 255000, "pasta", "1473093295043-cdd812d0e601", ["lunch", "vegetarian"]),
    ("tiramisu", "Classic Tiramisu", "Espresso-soaked ladyfingers, mascarpone, and cocoa.", 115000, "dessert", "1571877227200-a0d98ea607e9", ["promo"]),
    ("cheesecake", "Burnt Basque Cheesecake", "Caramelized cheesecake with berry compote.", 125000, "dessert", "1565958011703-44f9829ba187", ["recommended"]),
    ("cold-brew", "Orange Cold Brew", "Slow-steeped coffee with fresh orange and tonic.", 75000, "drink", "1517701604599-bb29b565090c", ["morning"]),
    ("berry-tea", "Forest Berry Iced Tea", "Black tea infused with berries, citrus, and mint.", 70000, "drink", "1556679343-c7306c1976bc", ["morning", "lunch", "promo"]),
    ("family-combo", "Rustic Family Feast", "Chicken, pasta, salad, dessert, and drinks for four.", 890000, "combo", "1555939594-58d7cb561ad1", ["lunch", "dinner", "promo"]),
]

promotion_catalog = [
    ("happy-hour", "Happy Hour - 30% Off", "Selected drinks from 4:00 PM to 6:00 PM", "percent", 30, "martini", 14),
    ("birthday-dessert", "Complimentary Dessert", "For advance birthday reservations", "fixed", 125000, "cake", 60),
    ("weekday-lunch", "Weekday Lunch - 15% Off", "Selected lunch dishes from Monday to Friday", "percent", 15, "gift", 45),
    ("family-combo-deal", "Family Combo Savings", "Save on the Rustic Family Feast", "fixed", 180000, "gift", 60),
    ("morning-coffee", "Morning Coffee Pairing", "Complimentary coffee with a breakfast set", "fixed", 75000, "coffee", 30),
    ("seafood-weekend", "Seafood Weekend - 20% Off", "Selected seafood dishes every weekend", "percent", 20, "gift", 90),
]


writes: list[tuple[str, str, dict]] = []


def add(collection: str, document_id: str, data: dict):
    writes.append((collection, document_id, data))


for index, (category_id, name) in enumerate(categories):
    add("categories", category_id, {"name": name, "slug": category_id, "sortOrder": index, "isActive": True, "imageUrl": ""})

for index, (item_id, name, description, price, category_id, photo_id, tags) in enumerate(menu_catalog):
    add("menu_items", item_id, {
        "id": item_id,
        "restaurantId": "main-restaurant",
        "name": name,
        "description": description,
        "price": price,
        "categoryId": category_id,
        "category": category_id,
        "imageUrl": image(photo_id),
        "rating": round(4.4 + (index % 6) / 10, 1),
        "totalReviews": 18 + index * 7,
        "isAvailable": index not in (12, 19),
        "isActive": True,
        "isRecommended": "recommended" in tags,
        "isSignature": "signature" in tags,
        "tags": tags,
        "createdAt": timestamp(NOW - dt.timedelta(days=30 - index)),
        "updatedAt": timestamp(NOW),
    })

for promotion_id, title, description, discount_type, value, icon, days in promotion_catalog:
    add("promotions", promotion_id, {
        "title": title,
        "description": description,
        "discountType": discount_type,
        "discountValue": value,
        "startTime": timestamp(NOW - dt.timedelta(days=1)),
        "endTime": timestamp(NOW + dt.timedelta(days=days)),
        "isActive": True,
        "iconType": icon,
    })

for index in range(18):
    number = index + 1
    table = {
        "tableName": f"T{number}",
        "capacity": [2, 4, 4, 6, 2, 8][index % 6],
        "area": "Garden" if index < 6 else "Main Dining" if index < 14 else "Private Room",
        "status": ["available", "available", "reserved", "occupied"][index % 4],
        "positionX": 70 + (index % 4) * 95,
        "positionY": 110 + (index // 4) * 120,
        "shape": "circle" if index % 2 == 0 else "rect",
        "isActive": True,
    }
    add("tables", f"t{number}", table)
    add("restaurant_tables", f"t{number}", {**table, "id": f"t{number}", "restaurantId": "main-restaurant"})

names = ["Alex Morgan", "Emma Wilson", "Daniel Lee", "Sophia Nguyen", "Oliver Tran", "Mia Pham", "Lucas Vo", "Grace Hoang"]
times = ["07:30", "09:00", "11:30", "12:30", "18:00", "19:30", "20:30"]
statuses = ["pending", "confirmed", "completed", "cancelled"]
for index in range(20):
    user_id = USER_ID if index % 2 == 0 else f"seed-guest-{index + 1}"
    add("bookings", f"seed-booking-{index + 1}", {
        "userId": user_id,
        "customerName": "Nguyen" if user_id == USER_ID else names[index % len(names)],
        "customerPhone": f"090{1200000 + index}",
        "tableId": f"t{index % 18 + 1}",
        "numberOfGuests": 2 + index % 7,
        "bookingDate": timestamp(NOW + dt.timedelta(days=index - 8)),
        "bookingTime": times[index % len(times)],
        "note": "Please prepare a quiet table." if index % 4 == 0 else "",
        "status": statuses[index % len(statuses)],
        "preOrderItems": [],
        "totalPreOrderAmount": 0,
        "createdAt": timestamp(NOW - dt.timedelta(days=20 - index)),
        "updatedAt": timestamp(NOW),
    })

for index in range(16):
    first = menu_catalog[index % len(menu_catalog)]
    second = menu_catalog[(index + 5) % len(menu_catalog)]
    quantity = index % 3 + 1
    subtotal = first[3] * quantity + second[3]
    discount = int(subtotal * 0.1) if index % 4 == 0 else 0
    completed = index % 4 != 3
    item_time = timestamp(NOW - dt.timedelta(days=index))
    add("orders", f"seed-order-{index + 1}", {
        "userId": USER_ID if index % 2 == 0 else f"seed-guest-{index + 1}",
        "bookingId": "",
        "tableId": f"t{index % 18 + 1}",
        "items": [
            {"itemId": first[0], "name": first[1], "price": first[3], "quantity": quantity, "imageUrl": image(first[5]), "addedAt": item_time},
            {"itemId": second[0], "name": second[1], "price": second[3], "quantity": 1, "imageUrl": image(second[5]), "addedAt": item_time},
        ],
        "subtotal": subtotal,
        "discount": discount,
        "totalAmount": subtotal - discount,
        "status": "completed" if completed else "pending",
        "paymentStatus": "paid" if completed else "unpaid",
        "paymentMethod": "cash" if index % 2 == 0 else "card",
        "createdAt": item_time,
        "completedAt": item_time if completed else None,
    })

review_names = ["Ava Nguyen", "Noah Tran", "Lily Pham", "Ethan Le", "Chloe Vo", "James Hoang", "Isabella Do", "Henry Bui"]
comments = [
    "Beautiful presentation, balanced seasoning, and attentive service.",
    "Fresh ingredients and a warm dining room made the meal memorable.",
    "The portion was generous and every component worked well together.",
    "Service was quick, friendly, and thoughtful throughout our visit.",
    "A polished dish with excellent texture and a clean finish.",
]
for index in range(25):
    restaurant_review = index % 5 == 0
    add("reviews", f"seed-review-{index + 1}", {
        "userId": USER_ID if index == 0 else f"seed-reviewer-{index + 1}",
        "userName": review_names[index % len(review_names)],
        "userAvatarUrl": "",
        "type": "restaurant" if restaurant_review else "food",
        "targetId": None if restaurant_review else menu_catalog[index % len(menu_catalog)][0],
        "rating": 4 + index % 2,
        "comment": comments[index % len(comments)],
        "createdAt": timestamp(NOW - dt.timedelta(days=index + 1)),
    })

for index in range(10):
    add("notifications", f"seed-notification-{index + 1}", {
        "userId": USER_ID,
        "title": ["Booking confirmed", "Order update", "New promotion"][index % 3],
        "message": ["Your table reservation has been confirmed.", "Your order status has been updated.", "A new dining offer is now available."][index % 3],
        "type": ["booking", "order", "promotion"][index % 3],
        "isRead": index % 3 == 0,
        "createdAt": timestamp(NOW - dt.timedelta(hours=index * 8)),
    })

add("restaurants", "main-restaurant", {
    "name": "Rustic Kitchen",
    "description": "Refined dining with warm hospitality and seasonal ingredients.",
    "address": "Ho Chi Minh City, Vietnam",
    "phone": "0909990000",
    "email": "hello@rustickitchen.vn",
    "openingTime": "07:00",
    "closingTime": "22:30",
    "isActive": True,
    "updatedAt": timestamp(NOW),
})

for item_id in ["risotto", "ribeye", "salmon", "berry-pancakes"]:
    add(f"users/{USER_ID}/favorites", item_id, {"updatedAt": timestamp(NOW)})
for item_id, name, _, price, _, photo_id, _ in menu_catalog[:3]:
    add(f"users/{USER_ID}/cart", item_id, {
        "itemId": item_id,
        "name": name,
        "price": price,
        "quantity": 1,
        "imageUrl": image(photo_id),
        "addedAt": timestamp(NOW),
    })

for legacy_id in ["SD1k8unQ07W595QJ0HpW", "WwCMPAA9MQoAS5Jx9e4X", "bo-luc-lac", "bun-cha", "ca-phe-sua", "cha-gio", "che-khuc-bach", "com-ga", "mi-y", "pho-bo", "salad-ca-hoi", "tra-dao"]:
    add("menu_items", legacy_id, {"isActive": True, "updatedAt": timestamp(NOW)})


def commit_batch(token: str, batch: list[tuple[str, str, dict]]):
    payload = {"writes": []}
    for collection, document_id, data in batch:
        document_name = f"{DOCUMENT_ROOT}/{collection}/{document_id}"
        payload["writes"].append({
            "update": {"name": document_name, "fields": encode_fields(data)},
            "updateMask": {"fieldPaths": list(data.keys())},
        })
    request = urllib.request.Request(
        f"https://firestore.googleapis.com/v1/projects/{PROJECT_ID}/databases/{DATABASE_ID}/documents:commit",
        data=json.dumps(payload).encode(),
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        details = error.read().decode()
        raise RuntimeError(f"Firestore commit failed ({error.code}): {details}") from error


def main():
    token = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
    for start in range(0, len(writes), 200):
        commit_batch(token, writes[start:start + 200])
    counts: dict[str, int] = {}
    for collection, _, _ in writes:
        counts[collection] = counts.get(collection, 0) + 1
    print(json.dumps({"project": PROJECT_ID, "writes": len(writes), "plannedByPath": counts}, indent=2))


if __name__ == "__main__":
    main()
