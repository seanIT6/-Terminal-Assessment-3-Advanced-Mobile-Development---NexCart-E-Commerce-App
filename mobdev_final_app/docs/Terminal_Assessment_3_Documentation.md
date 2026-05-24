# Terminal Assessment 3 — Project Documentation

**Course:** Mobile Application Development  
**Week:** 18 — Final Project  
**Project Title:** NexCart — E-Commerce Mobile Application  
**Submission Deadline:** May 26, 2026  
**Platform:** Flutter (Android APK)

---

## Group Members

| # | Name | Student ID | Role |
|---|------|------------|------|
| 1 | _[Full Name]_ | _[ID]_ | UI/UX Designer |
| 2 | _[Full Name]_ | _[ID]_ | API / Integration Developer |
| 3 | _[Full Name]_ | _[ID]_ | Database Manager |
| 4 | _[Full Name]_ | _[ID]_ | Testing & Documentation |
| 5 | _[Full Name]_ | _[ID]_ | Presenter / Integration Lead |

**GitHub Repository (optional):** _[paste link if submitted]_

---

## 1. App Description

NexCart is a full-featured e-commerce mobile application built with Flutter. Users can browse products from an online catalog, search and filter items, manage a shopping cart, and complete checkout with multiple payment options including NexCart Wallet, NexCart PayLater, NexCart Coins, and Cash on Delivery. Orders are confirmed through an in-app store chat flow before being saved locally. The Me tab provides purchase tracking (To Pay, To Ship, To Receive, To Rate), a digital wallet hub, profile and security settings, and notifications.

The app is designed for the Philippine market, using peso (₱) currency formatting and delivery features such as GPS-based address lookup at checkout.

---

## 2. Objectives

1. Design a responsive multi-screen user interface with consistent NexCart branding (red theme).
2. Implement state management using **Provider** to synchronize UI, cart, orders, wallet, and settings.
3. Persist order data locally using **SQLite (sqflite)** with full **CRUD** operations.
4. Integrate a public **REST API** (FakeStore) to load and display product catalog data.
5. Use **device features** (GPS location, image picker, QR codes) to enhance the shopping experience.
6. Deliver a deployment-ready **APK** with documentation and test evidence for oral defense.

---

## 3. Problem Solved

Many students and casual shoppers need a simple, offline-capable shopping app that combines product browsing, secure checkout, order tracking, and digital wallet features in one mobile experience. NexCart solves this by combining live product data from a REST API with local SQLite storage so order history remains available even after the app is closed, while wallet and profile preferences are kept on the device for quick access.

---

## 4. Flutter Packages Used

| Package | Version (approx.) | Purpose in NexCart |
|---------|-------------------|-------------------|
| `provider` | ^6.1.2 | State management (cart, orders, auth, catalog, wallet, chat) |
| `sqflite` | ^2.3.3+1 | SQLite local database for orders |
| `path` | ^1.9.0 | Database file path helpers |
| `http` | ^1.2.2 | REST API calls to FakeStore |
| `shared_preferences` | ^2.3.2 | Login session, profile, wallet balances, settings |
| `geolocator` | ^14.0.2 | GPS location at checkout |
| `geocoding` | ^4.0.0 | Convert coordinates to address text |
| `image_picker` | ^1.1.2 | Profile photo from gallery/camera |
| `qr_flutter` | ^4.1.0 | Wallet “Request money” QR code |
| `intl` | ^0.20.2 | Philippine peso (₱) formatting |
| `collection` | ^1.19.1 | Utility collections |
| `path_provider` | ^2.1.4 | File paths for profile images |

---

## 5. State Management — Provider

NexCart uses the **Provider** package. Providers are registered in `lib/main.dart` via `MultiProvider`:

- **AuthProvider** — login/logout, session email  
- **CatalogProvider** — API products, search, filters  
- **CartProvider** — cart lines and quantities  
- **OrdersProvider** — order list and SQLite CRUD  
- **WalletProvider** — wallet, coins, PayLater bills  
- **ChatProvider** — store chat and order confirmation  
- **SettingsProvider** / **UserProfileProvider** — theme, profile, addresses  
- **ProfileProvider** — profile image path  

When data changes, providers call `notifyListeners()` and screens rebuild using `context.watch` or `Consumer`.

**[INSERT SCREENSHOT: Figure 1 — Provider setup in main.dart or project folder structure under lib/providers/]**

*Label for screenshot: **Figure 1 — State management (Provider) and project structure***

---

## 6. Local Database — SQLite (sqflite)

### 6.1 Database overview

| Item | Value |
|------|--------|
| Technology | SQLite via **sqflite** |
| Database file name | `mobdev_store.db` |
| Location on device | App private storage (`databases/`) |
| Main table | `orders` |
| Helper class | `lib/services/database_helper.dart` |
| Provider | `lib/providers/orders_provider.dart` |

### 6.2 Table structure — `orders`

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER (PK) | Auto-increment order ID |
| `item_count` | INTEGER | Total quantity of items |
| `total` | REAL | Order total (₱) |
| `payment_method` | TEXT | e.g. NexCart Wallet, Cash on Delivery |
| `status` | TEXT | `to_pay`, `to_ship`, `to_receive`, `to_rate` |
| `created_at` | INTEGER | Timestamp (ms) |
| `address` | TEXT | Delivery address |
| `shipping_method` | TEXT | Door-to-door or self pick-up |
| `product_protection` | INTEGER | 0 or 1 |
| `message_seller` | TEXT | Optional note |
| `e_receipt` | INTEGER | 0 or 1 |
| `items_json` | TEXT | JSON list of products |
| `installment_months` | TEXT | PayLater months (if used) |
| `subtotal` | REAL | Merchandise subtotal |
| `discount` | REAL | Total discounts applied |

### 6.3 CRUD operations

| CRUD | User action in app | Code method |
|------|-------------------|-------------|
| **Create** | Checkout → Store chat → Confirm & Finalize order | `insertOrder()` |
| **Read** | Me → My Purchases (all tabs) | `getOrders()` / `getOrdersByStatus()` |
| **Update** | Tap “Mark as paid/shipped/received” on order card | `updateOrderStatus()` |
| **Delete** | Delete order from orders screen | `deleteOrder()` |

**Order status rules:**

- **Cash on Delivery** → starts in **To Pay**  
- **Other payment methods** (Wallet, PayLater, card, etc.) → starts in **To Ship**

### 6.4 User data (not in SQLite)

Login state, profile, addresses, bank cards, wallet balance, and chat threads are stored in **SharedPreferences** (`lib/services/preferences_service.dart`). The assessment CRUD requirement is fulfilled by the **orders** table in SQLite.

**[INSERT SCREENSHOT: Figure 2 — SQLite Viewer showing `mobdev_store.db` and the `orders` table with at least one row]**

*Label for screenshot: **Figure 2 — SQLite database (`orders` table)***

**[INSERT SCREENSHOT: Figure 3 — Same order visible in app under Me → My Purchases (To Pay or To Ship)]**

*Label for screenshot: **Figure 3 — Order in app matching SQLite record***

---

## 7. REST API Integration

| Item | Detail |
|------|--------|
| API | FakeStore API |
| Endpoint | `https://fakestoreapi.com/products` |
| Service file | `lib/services/product_service.dart` |
| Model | `lib/models/product.dart` (`Product.fromJson`) |
| Provider | `lib/providers/catalog_provider.dart` |
| UI | Home screen, Search screen, Product detail |

**Flow:** HTTP GET → JSON decode → `List<Product>` → displayed in grid/list. Errors (timeout, non-200 status) are caught and shown to the user.

**[INSERT SCREENSHOT: Figure 4 — Home screen with products loaded from API]**

*Label for screenshot: **Figure 4 — REST API products on Home screen***

**[INSERT SCREENSHOT: Figure 5 — Product detail screen (optional but recommended)]**

*Label for screenshot: **Figure 5 — Product detail from API data***

---

## 8. Device Features Implemented

| Feature | Plugin | Where used in NexCart |
|---------|--------|------------------------|
| **GPS / Location** | `geolocator`, `geocoding` | Checkout → “Use current location (GPS)” |
| **Image Picker** | `image_picker` | Profile / settings — photo from gallery or camera |
| **QR Code** | `qr_flutter` | NexCart Wallet → Request (receive money QR); Scan & Pay UI |

**[INSERT SCREENSHOT: Figure 6 — Checkout with delivery address and GPS button visible]**

*Label for screenshot: **Figure 6 — GPS location feature at checkout***

**[INSERT SCREENSHOT: Figure 7 — Profile or settings with image picker / profile photo]**

*Label for screenshot: **Figure 7 — Image picker (profile photo)***

**[INSERT SCREENSHOT: Figure 8 — NexCart Wallet Request QR or Scan & Pay screen]**

*Label for screenshot: **Figure 8 — QR code (Wallet Request or Scan & Pay)***

---

## 9. User Interface & Navigation

### 9.1 Main screens

| Screen | Purpose |
|--------|---------|
| Login | Email/password validation, session start |
| Home | Product catalog, categories, search entry |
| Search | Dedicated product search |
| Product detail | Title, price, description, add to cart |
| Cart | Quantities, select items, proceed to checkout |
| Checkout | Address, shipping, vouchers, payment, coins |
| Store chat | Order confirmation before finalize |
| Notifications | App notifications list |
| Me | Profile header, My Purchases tabs, My Wallet |
| Settings | Account, security, addresses, bank cards, dark mode |

### 9.2 Bottom navigation

Home · Notifications · Me

**[INSERT SCREENSHOT: Figure 9 — Login screen]**

*Label for screenshot: **Figure 9 — Login screen with form validation***

**[INSERT SCREENSHOT: Figure 10 — Main shell / Home with bottom navigation]**

*Label for screenshot: **Figure 10 — Home screen and bottom navigation***

**[INSERT SCREENSHOT: Figure 11 — Cart screen]**

*Label for screenshot: **Figure 11 — Shopping cart***

**[INSERT SCREENSHOT: Figure 12 — Checkout screen (payment methods visible)]**

*Label for screenshot: **Figure 12 — Checkout screen***

**[INSERT SCREENSHOT: Figure 13 — Store chat order confirmation card]**

*Label for screenshot: **Figure 13 — Store chat order confirmation***

**[INSERT SCREENSHOT: Figure 14 — Order success popup (Chibi Dante celebration)]**

*Label for screenshot: **Figure 14 — Order placed celebration popup***

**[INSERT SCREENSHOT: Figure 15 — Me screen — My Purchases tabs (To Pay / To Ship / etc.)]**

*Label for screenshot: **Figure 15 — My Purchases order tracking***

**[INSERT SCREENSHOT: Figure 16 — Me screen — My Wallet section]**

*Label for screenshot: **Figure 16 — My Wallet (Wallet, Coins, PayLater)***

**[INSERT SCREENSHOT: Figure 17 — Settings — Account & Security]**

*Label for screenshot: **Figure 17 — Settings screen***

---

## 10. Key Features Summary

- Product catalog from FakeStore REST API  
- Search, filters, and product detail  
- Cart with quantity control  
- Checkout with vouchers, NexCart Coins, multiple payment methods  
- Store chat order confirmation before placing order  
- SQLite persistence for all orders  
- Purchase pipeline: To Pay → To Ship → To Receive → To Rate  
- NexCart Wallet (Cash In, Scan & Pay, Send Money, Request QR)  
- NexCart Coins daily check-in  
- NexCart PayLater bills with due date and penalty  
- GPS delivery address  
- Profile photo via image picker  
- Light/dark theme in settings  

---

## 11. Test Cases

*Fill **Actual Result** and **Status** after running each test on May 25–26.*

### 11.1 Functional tests (minimum 5)

| # | Feature | Test steps | Expected result | Actual result | Status |
|---|---------|------------|-----------------|---------------|--------|
| 1 | Login | Open app → enter valid email & password (6+ chars) → Login | User enters main app (Home) | | ☐ Pass ☐ Fail |
| 2 | API fetch | From Home, wait for load | Product list displays with images/titles/prices | | ☐ Pass ☐ Fail |
| 3 | Add to cart & checkout | Add item → Cart → Checkout → fill address | Checkout screen shows selected items and total | | ☐ Pass ☐ Fail |
| 4 | GPS location | On Checkout, tap “Use current location (GPS)” → allow permission | Address field fills with location text | | ☐ Pass ☐ Fail |
| 5 | Save order (SQLite Create) | Complete checkout → Store chat → Confirm & Finalize | Order appears under Me → correct tab (To Pay or To Ship) | | ☐ Pass ☐ Fail |
| 6 | Read orders | Open Me → each purchase tab | Orders list matches placed orders | | ☐ Pass ☐ Fail |
| 7 | Update order status | On order card, tap status advance button | Order moves to next status/tab | | ☐ Pass ☐ Fail |
| 8 | Wallet | Me → NexCart Wallet → Cash In | Balance increases | | ☐ Pass ☐ Fail |

### 11.2 Error tests (minimum 2)

| # | Feature | Test steps | Expected result | Actual result | Status |
|---|---------|------------|-----------------|---------------|--------|
| E1 | Invalid login | Login with invalid email or short password | Error message shown; user stays on login | | ☐ Pass ☐ Fail |
| E2 | Empty address | Checkout without address → continue | Snackbar/error; order not placed | | ☐ Pass ☐ Fail |
| E3 | API / network | _(optional)_ Turn off internet → open Home | Error message; app does not crash | | ☐ Pass ☐ Fail |

**[INSERT SCREENSHOT: Figure 18 — Failed login error message]**

*Label for screenshot: **Figure 18 — Error test: invalid login***

**[INSERT SCREENSHOT: Figure 19 — Checkout validation error (empty address)]**

*Label for screenshot: **Figure 19 — Error test: validation at checkout***

**[INSERT SCREENSHOT: Figure 20 — Terminal output of `flutter test` showing tests passed]**

*Label for screenshot: **Figure 20 — Automated unit tests (`flutter test`)***

---

## 12. Challenges Encountered

1. **Order status routing** — Ensuring Cash on Delivery orders go to **To Pay** while prepaid methods go to **To Ship** required central logic in `OrderStatusUtil` and the orders provider.  
2. **Checkout → chat → finalize flow** — Coordinating cart state, chat confirmation, SQLite insert, and wallet payment in one sequence.  
3. **SQLite on device vs PC** — The database file lives on the phone; we created `scripts/pull_sqlite.bat` to export `mobdev_store.db` for viewing in Cursor with SQLite Viewer.  
4. **Database migrations** — Adding new columns to `orders` required `onUpgrade` in `database_helper.dart` for existing installs.  
5. **UI polish** — Wallet logos, clean list tiles, and order celebration popup for better user feedback.

---

## 13. Future Improvements

- Real user accounts stored in SQLite with secure password hashing  
- Backend server sync for orders across devices  
- Real payment gateway integration (GCash, Maya, cards)  
- Push notifications for order status updates  
- Live camera QR scanner for Scan & Pay  
- Product reviews and ratings linked to SQLite  
- Admin panel for inventory management  

---

## 14. Deliverables Checklist (Submission — May 26)

| # | Deliverable | File / location | Done |
|---|-------------|-----------------|------|
| 1 | Flutter source code | Folder `mobdev_final_app` (zip if required) | ☐ |
| 2 | Release APK | `build/app/outputs/flutter-apk/app-release.apk` | ☐ |
| 3 | This documentation | PDF/Word export of this document | ☐ |
| 4 | Screenshots | Figures 1–20 (or as many as captured) | ☐ |
| 5 | Test case table | Section 11 completed | ☐ |
| 6 | GitHub link | Optional — paste in cover section | ☐ |

**Build APK command:**

```text
cd mobdev_final_app
flutter pub get
flutter build apk --release
```

---

## 15. Oral Defense Guide (10–15 minutes, Group of 5)

| Order | Member (role) | Time | What to say / demo |
|-------|---------------|------|---------------------|
| 1 | Presenter | 1–2 min | Intro: NexCart, problem, target users |
| 2 | UI/UX | 2 min | Demo: Login → Home → Search → Cart → Checkout → Me |
| 3 | API Developer | 2 min | FakeStore URL, `product_service.dart`, JSON → Product model, error handling — **Figure 4** |
| 4 | Database Manager | 3 min | SQLite file `mobdev_store.db`, table `orders`, CRUD table — **Figures 2–3**, open `database_helper.dart` |
| 5 | Testing & Docs | 1 min | Test cases Section 11, `flutter test` — **Figure 20** |
| All | Q&A | 5 min | Each member must answer questions on any part |

**Database member script (short):**

> “Orders are saved in SQLite using sqflite. The file is mobdev_store.db with one table called orders. Create happens when the user finalizes in store chat. Read happens on the Me screen. Update when they tap the status button. Delete from the orders screen. We exported the database with pull_sqlite.bat and verified rows in SQLite Viewer.”

---

## Appendix A — Screenshot checklist (quick reference)

Copy this list when taking screenshots. Save files as `Figure01_login.png`, etc.

| Figure | Label (use as image caption in Word) | What to capture |
|--------|--------------------------------------|-----------------|
| 1 | State management (Provider) | `main.dart` MultiProvider OR `lib/providers` folder in IDE |
| 2 | SQLite `orders` table | Cursor SQLite Viewer — `local_db/mobdev_store.db` |
| 3 | Order in app | Me → My Purchases with visible order |
| 4 | API products | Home screen with product grid |
| 5 | Product detail | Single product page |
| 6 | GPS checkout | Checkout + “Use current location” button |
| 7 | Image picker | Profile photo / picker dialog |
| 8 | QR wallet | Wallet Request QR screen |
| 9 | Login | Login form |
| 10 | Home + nav | Home + bottom bar (Home, Notifications, Me) |
| 11 | Cart | Cart with items |
| 12 | Checkout | Full checkout with payment section |
| 13 | Store chat | Order confirmation message in chat |
| 14 | Celebration | Chibi Dante “Order placed!” popup |
| 15 | My Purchases | Tabs To Pay / To Ship / To Receive / To Rate |
| 16 | My Wallet | Wallet, Coins, PayLater tiles |
| 17 | Settings | Account & Security list |
| 18 | Error login | Invalid login error |
| 19 | Error checkout | Empty address error |
| 20 | flutter test | Terminal: “All tests passed!” |

---

## Appendix B — Project folder structure (for report)

```text
mobdev_final_app/
├── lib/
│   ├── main.dart
│   ├── constants/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   │   ├── database_helper.dart    ← SQLite
│   │   ├── product_service.dart    ← REST API
│   │   ├── preferences_service.dart
│   │   └── location_service.dart   ← GPS
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── assets/
├── local_db/                       ← exported SQLite (for demo)
├── scripts/pull_sqlite.bat         ← export DB from phone
├── test/                           ← unit tests
└── pubspec.yaml
```

---

*End of documentation — NexCart Terminal Assessment 3*
