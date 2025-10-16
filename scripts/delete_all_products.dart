import 'dart:convert';
import 'package:http/http.dart' as http;

/// Delete all products from the database
void main() async {
  print('🗑️  Deleting all products...\n');

  const baseUrl = 'http://127.0.0.1:8090';

  try {
    // Get all products
    final response = await http.get(
      Uri.parse('$baseUrl/api/collections/products/records?perPage=500'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final products = data['items'] as List;

      print('Found ${products.length} products to delete.\n');

      int deleted = 0;
      for (final product in products) {
        final id = product['id'];
        final deleteResponse = await http.delete(
          Uri.parse('$baseUrl/api/collections/products/records/$id'),
        );

        if (deleteResponse.statusCode == 204) {
          deleted++;
          print('✅ Deleted product $id');
        } else {
          print('❌ Failed to delete product $id');
        }
      }

      print('\n✅ Deleted $deleted products!');
    } else {
      print('❌ Failed to fetch products: ${response.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
}
