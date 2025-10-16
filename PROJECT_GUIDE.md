# Flutter Pocketbase App - Complete Tutorial Guide

A complete Flutter application demonstrating CRUD operations with Pocketbase backend, Provider state management, and modern UI/UX.

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [System Architecture](#system-architecture)
3. [UX/UI Features](#uxui-features)
4. [Setup Instructions](#setup-instructions)
5. [Model Classes](#model-classes)
6. [Database Schema](#database-schema)
7. [Scripts Usage](#scripts-usage)
8. [ListView Implementation](#listview-implementation)
9. [UpdateView Implementation](#updateview-implementation)
10. [Running the Application](#running-the-application)

---

## 1. Project Overview

### Technologies Used
- **Flutter**: Cross-platform UI framework
- **Pocketbase**: Open-source backend (SQLite + REST API)
- **Provider**: State management
- **Faker**: Generate dummy data for testing
- **HTTP**: API communication

### Project Structure
```
flutter_pocketbase_app/
├── lib/
│   ├── main.dart                    # App entry point with Provider setup
│   ├── models/
│   │   └── product.dart             # Product model class
│   ├── services/
│   │   └── product_service.dart     # Pocketbase service layer
│   └── views/
│       ├── product_list_view.dart   # Product list UI
│       └── product_update_view.dart # Product edit UI
├── scripts/
│   ├── setup_collections.dart       # Creates collections
│   ├── manual_setup.dart            # Alternative setup script
│   └── seed_data.dart               # Seeds fake data
├── pocketbase/
│   ├── pocketbase.exe               # Pocketbase server
│   └── pb_data/                     # Database files
└── pubspec.yaml                     # Dependencies

```

---

## 2. System Architecture

### Application Flow
```
User Interface (Views)
       ↕
Provider (State Management)
       ↕
ProductService (Business Logic)
       ↕
HTTP/Pocketbase SDK
       ↕
Pocketbase Server (REST API)
       ↕
SQLite Database
```

### Key Components

1. **Model Layer** (`lib/models/product.dart`)
   - Defines data structure
   - Handles JSON serialization/deserialization
   - Provides type safety

2. **Service Layer** (`lib/services/product_service.dart`)
   - CRUD operations
   - State management with Provider
   - Error handling
   - Real-time updates support

3. **View Layer** (`lib/views/`)
   - ProductListView: Display all products
   - ProductUpdateView: Edit product details

4. **Backend** (Pocketbase)
   - REST API endpoints
   - Database management
   - Admin dashboard

---

## 3. UX/UI Features

### ProductListView Features
- ✅ Pull-to-refresh functionality
- ✅ Product cards with images
- ✅ Category chips and price display
- ✅ Stock status indicators
- ✅ Swipe/tap to delete with confirmation
- ✅ Loading states
- ✅ Empty state messaging
- ✅ Error handling with retry

### ProductUpdateView Features
- ✅ Pre-filled form fields
- ✅ Input validation
- ✅ Category dropdown
- ✅ Stock toggle switch
- ✅ Image URL preview
- ✅ Product metadata display
- ✅ Save button with loading state
- ✅ Success/error feedback

### Design Principles
- Material Design 3
- Responsive layouts
- User-friendly error messages
- Visual feedback for all actions
- Clean and modern UI

---

## 4. Setup Instructions

### Step 1: Start Pocketbase Server

```bash
cd flutter_pocketbase_app/pocketbase
./pocketbase.exe serve
```

Server will start at: http://127.0.0.1:8090

### Step 2: Create Admin Account (Manual Method - RECOMMENDED)

1. Open your browser and go to: http://127.0.0.1:8090/_/
2. Create an admin account with:
   - Email: `admin@example.com`
   - Password: `admin123456`

### Step 3: Create Products Collection

**Option A: Using Web Dashboard (RECOMMENDED)**
1. Log in to the admin dashboard
2. Click "Collections" → "New Collection"
3. Name it: `products`
4. Add the following fields:

| Field Name | Type | Required | Options |
|------------|------|----------|---------|
| name | text | ✅ | min: 1, max: 200 |
| description | text | ❌ | max: 1000 |
| price | number | ✅ | min: 0 |
| category | select | ✅ | values: Electronics, Clothing, Food, Books, Other |
| in_stock | bool | ❌ | - |
| image_url | text | ❌ | max: 500 |

5. Set all API rules to empty (`""`) for public access (development only)

**Option B: Using Script**
```bash
cd flutter_pocketbase_app
dart run scripts/manual_setup.dart
```

---

## 5. Model Classes

### Product Model (`lib/models/product.dart`)

The Product model represents a product entity with the following structure:

```dart
class Product {
  final String id;              // Unique ID from Pocketbase
  final String name;            // Product name (required)
  final String? description;    // Optional description
  final double price;           // Price (required, >= 0)
  final String category;        // Category (Electronics, Clothing, etc.)
  final bool inStock;           // Availability status
  final String? imageUrl;       // Optional image URL
  final DateTime created;       // Creation timestamp
  final DateTime updated;       // Last update timestamp
}
```

**Key Methods:**
- `fromJson()`: Converts API response to Product object
- `toJson()`: Converts Product to JSON for API requests
- `copyWith()`: Creates modified copy (immutable pattern)

**Example Usage:**
```dart
// Creating from API response
final product = Product.fromJson(json);

// Sending to API
final jsonData = product.toJson();

// Updating a field
final updatedProduct = product.copyWith(price: 29.99);
```

---

## 6. Database Schema

### Products Collection Schema

```json
{
  "name": "products",
  "type": "base",
  "schema": [
    {
      "name": "name",
      "type": "text",
      "required": true,
      "options": {"min": 1, "max": 200}
    },
    {
      "name": "description",
      "type": "text",
      "required": false,
      "options": {"max": 1000}
    },
    {
      "name": "price",
      "type": "number",
      "required": true,
      "options": {"min": 0}
    },
    {
      "name": "category",
      "type": "select",
      "required": true,
      "options": {
        "maxSelect": 1,
        "values": ["Electronics", "Clothing", "Food", "Books", "Other"]
      }
    },
    {
      "name": "in_stock",
      "type": "bool",
      "required": false
    },
    {
      "name": "image_url",
      "type": "text",
      "required": false,
      "options": {"max": 500}
    }
  ]
}
```

### API Endpoints

- **List all**: `GET /api/collections/products/records`
- **Get one**: `GET /api/collections/products/records/:id`
- **Create**: `POST /api/collections/products/records`
- **Update**: `PATCH /api/collections/products/records/:id`
- **Delete**: `DELETE /api/collections/products/records/:id`

---

## 7. Scripts Usage

### Seed Data Script (`scripts/seed_data.dart`)

**Purpose**: Generate fake product data using the Faker package

**How it works:**
```dart
// 1. Connects to Pocketbase API
// 2. Generates random products with:
//    - Random names (adjective + category item)
//    - Random descriptions (using Faker)
//    - Random prices ($5 - $500)
//    - Random categories
//    - Random stock status (85% in stock)
//    - Random placeholder images

// 3. Sends POST requests to create records
// 4. Reports success/failure for each
```

**Usage:**
```bash
# Create 20 products (default)
dart run scripts/seed_data.dart

# Create 50 products
dart run scripts/seed_data.dart 50

# Create 100 products
dart run scripts/seed_data.dart 100
```

**Example Output:**
```
🌱 Starting data seeding...

📊 Generating 20 products...

✅ Created: Premium Wireless Headphones ($234.56)
✅ Created: Modern Cotton T-Shirt ($45.23)
✅ Created: Deluxe Organic Coffee ($18.99)
...

📊 Seeding completed!
   ✅ Successfully created: 20 products
```

**Faker Integration:**
- Uses `faker.lorem.sentences()` for descriptions
- Combines adjectives + product templates for variety
- Generates unique image URLs using `picsum.photos`

---

## 8. ListView Implementation

### ProductListView (`lib/views/product_list_view.dart`)

**Key Features:**

1. **Data Fetching with Provider**
```dart
// Access service via Provider
Consumer<ProductService>(
  builder: (context, productService, child) {
    final products = productService.products;
    // Build UI with products
  },
)
```

2. **Pull-to-Refresh**
```dart
RefreshIndicator(
  onRefresh: () async {
    await context.read<ProductService>().fetchProducts();
  },
  child: ListView.builder(...),
)
```

3. **ListView.builder for Performance**
```dart
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];
    return _ProductCard(product: product);
  },
)
```

4. **Product Card Widget**
- Image (80x80, with error handling)
- Name (bold, max 2 lines)
- Description (gray, max 2 lines)
- Price (large, primary color)
- Category chip
- Stock status badge
- Delete button

5. **Navigation to Edit Screen**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ProductUpdateView(product: product),
  ),
);
```

6. **Delete with Confirmation**
```dart
showDialog<bool>(
  builder: (context) => AlertDialog(
    title: Text('Delete Product'),
    content: Text('Are you sure?'),
    actions: [/* Cancel/Delete buttons */],
  ),
);
```

---

## 9. UpdateView Implementation

### ProductUpdateView (`lib/views/product_update_view.dart`)

**Form Structure:**

1. **Form Key for Validation**
```dart
final _formKey = GlobalKey<FormState>();
```

2. **Text Controllers** (Pre-filled with existing data)
```dart
late TextEditingController _nameController;
late TextEditingController _priceController;
// ... etc

@override
void initState() {
  _nameController = TextEditingController(text: widget.product.name);
  _priceController = TextEditingController(
    text: widget.product.price.toString()
  );
}
```

3. **Form Fields with Validation**

**Name Field:**
```dart
TextFormField(
  controller: _nameController,
  decoration: InputDecoration(
    labelText: 'Product Name *',
    prefixIcon: Icon(Icons.shopping_bag),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter product name';
    }
    if (value.length > 200) {
      return 'Name must be 200 characters or less';
    }
    return null;
  },
  maxLength: 200,
)
```

**Price Field:**
```dart
TextFormField(
  controller: _priceController,
  keyboardType: TextInputType.number,
  validator: (value) {
    final price = double.tryParse(value ?? '');
    if (price == null) return 'Please enter a valid number';
    if (price < 0) return 'Price must be 0 or greater';
    return null;
  },
)
```

**Category Dropdown:**
```dart
DropdownButtonFormField<String>(
  value: _selectedCategory,
  items: ProductCategory.all.map((category) {
    return DropdownMenuItem(value: category, child: Text(category));
  }).toList(),
  onChanged: (value) {
    setState(() => _selectedCategory = value!);
  },
)
```

**Stock Status Switch:**
```dart
SwitchListTile(
  title: Text('In Stock'),
  value: _inStock,
  onChanged: (value) => setState(() => _inStock = value),
  secondary: Icon(
    _inStock ? Icons.check_circle : Icons.cancel,
    color: _inStock ? Colors.green : Colors.red,
  ),
)
```

4. **Save Logic**
```dart
Future<void> _saveProduct() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isSaving = true);

  final updatedProduct = Product(/* ... */);

  final result = await context
      .read<ProductService>()
      .updateProduct(widget.product.id, updatedProduct);

  if (result != null) {
    // Success - show snackbar and go back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Product updated successfully')),
    );
    Navigator.pop(context);
  }

  setState(() => _isSaving = false);
}
```

5. **Image Preview**
```dart
if (_imageUrlController.text.isNotEmpty)
  Image.network(
    _imageUrlController.text,
    height: 200,
    errorBuilder: (context, error, stackTrace) {
      return Container(/* placeholder */);
    },
  )
```

---

## 10. Running the Application

### Complete Workflow:

**1. Ensure Pocketbase is running:**
```bash
cd flutter_pocketbase_app/pocketbase
./pocketbase.exe serve
```

**2. Create admin and collection** (see Step 2 & 3 in Setup Instructions)

**3. Seed data:**
```bash
cd flutter_pocketbase_app
dart run scripts/seed_data.dart 30
```

**4. Run Flutter app:**
```bash
# For Windows
flutter run -d windows

# For Chrome
flutter run -d chrome

# For Android emulator
flutter run

# For iOS simulator (Mac only)
flutter run -d ios
```

**5. Test the app:**
- View the product list
- Pull down to refresh
- Tap a product to edit it
- Modify fields and save
- Delete a product (swipe/tap delete icon)
- Observe real-time UI updates

---

## 🎯 Learning Objectives Achieved

### [1] Start Pocketbase ✅
- Downloaded and set up Pocketbase server
- Server running at `http://127.0.0.1:8090`
- Admin dashboard accessible

### [2] Create Collections and Tables ✅
- Created "products" collection
- Defined schema with 6 fields
- Set up API rules for CRUD operations

### [3] Model Class Definition ✅
- `Product` class in `lib/models/product.dart`
- Properties match database schema
- JSON serialization methods
- Immutable pattern with `copyWith`

### [4] Faker Script for Dummy Data ✅
- `scripts/seed_data.dart`
- Generates realistic product data
- Configurable count (default: 20)
- Uses Faker package for variety
- Example: `dart run scripts/seed_data.dart 50`

### [5] Display Results in Pocketbase ✅
- Admin dashboard: `http://127.0.0.1:8090/_/`
- View all products in database
- Inspect individual records
- Monitor API requests

### [6] ListView for Data Display ✅
- `ProductListView` widget
- `ListView.builder` for performance
- Product cards with images
- Pull-to-refresh
- Empty/loading/error states

### [7] UpdateView for Editing ✅
- `ProductUpdateView` widget
- Form with validation
- Pre-filled fields
- Dropdown for category
- Switch for stock status
- Save with loading indicator
- Success/error feedback

### [8] Project Overview ✅
See sections 1-3 above for:
- System architecture
- Technologies used
- UX/UI features
- Complete project structure

---

## 🔑 Key Commands Reference

```bash
# Start Pocketbase
cd flutter_pocketbase_app/pocketbase && ./pocketbase.exe serve

# Create admin (alternative method)
./pocketbase.exe superuser upsert admin@example.com admin123456

# Setup collection
dart run scripts/manual_setup.dart

# Seed data
dart run scripts/seed_data.dart [count]

# Run Flutter app
flutter pub get
flutter run -d windows

# View logs
flutter logs

# Hot reload (during development)
# Press 'r' in terminal or use IDE button
```

---

## 📚 Additional Resources

- **Pocketbase Docs**: https://pocketbase.io/docs/
- **Flutter Provider**: https://pub.dev/packages/provider
- **Faker Package**: https://pub.dev/packages/faker
- **Material Design 3**: https://m3.material.io/

---

## 🐛 Troubleshooting

**Pocketbase connection failed:**
- Ensure server is running
- Check `http://127.0.0.1:8090` in browser
- Verify firewall settings

**Admin auth failed:**
- Create admin via web UI: `http://127.0.0.1:8090/_/`
- Use correct credentials

**Flutter build errors:**
- Run `flutter clean`
- Run `flutter pub get`
- Check Flutter version: `flutter doctor`

**No products showing:**
- Check Pocketbase is running
- Verify collection exists
- Run seed script
- Check console for errors

---

## ✅ Complete!

You now have a fully functional Flutter app with:
- ✅ Pocketbase backend integration
- ✅ CRUD operations
- ✅ State management with Provider
- ✅ Modern UI with Material Design 3
- ✅ Real-time data updates
- ✅ Form validation
- ✅ Error handling
- ✅ Dummy data generation

**Next Steps:**
- Add create product functionality
- Implement search/filter
- Add image upload
- Deploy to production
- Add authentication for users
