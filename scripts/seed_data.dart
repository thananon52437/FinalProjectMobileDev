import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:faker/faker.dart';

/// Script to seed the Pocketbase database with fake product data
///
/// This script uses the Faker package to generate realistic dummy data:
/// - Random product names (combination of adjective + category item)
/// - Random descriptions
/// - Random prices between $5 and $500
/// - Random categories from predefined list
/// - Random stock status (mostly in stock)
/// - Random image URLs (placeholder images)
///
/// Usage:
///   dart run scripts/seed_data.dart [count]
///
/// Examples:
///   dart run scripts/seed_data.dart      # Creates 20 products (default)
///   dart run scripts/seed_data.dart 50   # Creates 50 products
void main(List<String> args) async {
  print('🌱 Starting data seeding...\n');

  const baseUrl = 'http://127.0.0.1:8090';
  final faker = Faker();
  final random = Random();

  // Parse count argument or use default
  int productCount = 20;
  if (args.isNotEmpty) {
    productCount = int.tryParse(args[0]) ?? 20;
  }

  print('📊 Generating $productCount products...\n');

  // Product categories must match the schema
  const categories = ['Electronics', 'Clothing', 'Food', 'Books', 'Other'];

  // Product name templates for each category
  final productTemplates = {
    'Electronics': [
      'Wireless Headphones',
      'Smart Watch',
      'Laptop Computer',
      'Gaming Mouse',
      'Bluetooth Speaker',
      'USB Cable',
      'Power Bank',
      'Webcam',
      'Keyboard',
      'Monitor'
    ],
    'Clothing': [
      'Cotton T-Shirt',
      'Denim Jeans',
      'Winter Jacket',
      'Running Shoes',
      'Baseball Cap',
      'Wool Sweater',
      'Summer Dress',
      'Leather Belt',
      'Sports Socks',
      'Hoodie'
    ],
    'Food': [
      'Organic Coffee',
      'Dark Chocolate',
      'Green Tea',
      'Protein Bar',
      'Olive Oil',
      'Pasta',
      'Rice',
      'Honey',
      'Granola',
      'Nuts Mix'
    ],
    'Books': [
      'Programming Guide',
      'Fiction Novel',
      'Cook Book',
      'Travel Guide',
      'Biography',
      'Self-Help Book',
      'Science Fiction',
      'History Book',
      'Art Book',
      'Dictionary'
    ],
    'Other': [
      'Yoga Mat',
      'Water Bottle',
      'Notebook',
      'Pen Set',
      'Wall Clock',
      'Plant Pot',
      'Desk Lamp',
      'Picture Frame',
      'Candle',
      'Backpack'
    ],
  };

  int successCount = 0;
  int failCount = 0;

  for (int i = 0; i < productCount; i++) {
    // Pick a random category
    final category = categories[random.nextInt(categories.length)];

    // Pick a random product template for that category
    final templates = productTemplates[category]!;
    final baseProductName = templates[random.nextInt(templates.length)];

    // Add a random adjective for variety
    final adjectives = [
      'Premium',
      'Deluxe',
      'Professional',
      'Portable',
      'Compact',
      'Modern',
      'Classic',
      'Vintage',
      'Eco-Friendly',
      'High-Quality'
    ];
    final productName =
        '${adjectives[random.nextInt(adjectives.length)]} $baseProductName';

    // Generate product data
    final product = {
      'name': productName,
      'description': faker.lorem.sentences(2).join(' '),
      'price': (random.nextDouble() * 495 + 5).toDouble(), // $5 - $500
      'category': category,
      'in_stock': random.nextInt(100) < 85, // 85% in stock
      'image_url':
          'https://picsum.photos/seed/${i + random.nextInt(1000)}/400/400',
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/collections/products/records'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(product),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        successCount++;
        print('✅ Created: ${product['name']} (\$${(product['price'] as double).toStringAsFixed(2)})');
      } else {
        failCount++;
        print('❌ Failed to create product: ${response.body}');
      }
    } catch (e) {
      failCount++;
      print('❌ Error creating product: $e');
    }

    // Small delay to avoid overwhelming the server
    await Future.delayed(const Duration(milliseconds: 50));
  }

  print('\n📊 Seeding completed!');
  print('   ✅ Successfully created: $successCount products');
  if (failCount > 0) {
    print('   ❌ Failed: $failCount products');
  }
  print('\n💡 You can view the products at: $baseUrl/_/');
  print('   Or start the Flutter app to see them in action!');
}
