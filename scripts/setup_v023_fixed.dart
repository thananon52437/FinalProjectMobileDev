import 'dart:convert';
import 'package:http/http.dart' as http;

/// Setup script for Pocketbase v0.23+ with correct API endpoints
void main() async {
  print('🚀 Creating products collection (Pocketbase v0.23)...\n');

  const baseUrl = 'http://127.0.0.1:8090';
  const adminEmail = 'admin@example.com';
  const adminPassword = 'admin123456';

  try {
    // NEW: Auth endpoint for v0.23+ uses _superusers collection
    print('🔐 Authenticating...');
    final authResponse = await http.post(
      Uri.parse('$baseUrl/api/collections/_superusers/auth-with-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'identity': adminEmail,
        'password': adminPassword,
      }),
    );

    if (authResponse.statusCode != 200) {
      print('❌ Auth failed! Status: ${authResponse.statusCode}');
      print('Response: ${authResponse.body}');
      return;
    }

    final authData = jsonDecode(authResponse.body);
    final adminToken = authData['token'];
    print('✅ Authenticated!\n');

    // Create collection
    print('📦 Creating products collection...');
    final collectionSchema = {
      'name': 'products',
      'type': 'base',
      'schema': [
        {
          'name': 'name',
          'type': 'text',
          'required': true,
          'options': {'min': 1, 'max': 200}
        },
        {
          'name': 'description',
          'type': 'text',
          'required': false,
          'options': {'max': 1000}
        },
        {
          'name': 'price',
          'type': 'number',
          'required': true,
          'options': {'min': 0}
        },
        {
          'name': 'category',
          'type': 'select',
          'required': true,
          'options': {
            'maxSelect': 1,
            'values': ['Electronics', 'Clothing', 'Food', 'Books', 'Other']
          }
        },
        {
          'name': 'in_stock',
          'type': 'bool',
          'required': false,
          'options': {}
        },
        {
          'name': 'image_url',
          'type': 'text',
          'required': false,
          'options': {'max': 500}
        },
      ],
      'listRule': '',
      'viewRule': '',
      'createRule': '',
      'updateRule': '',
      'deleteRule': '',
    };

    final createResponse = await http.post(
      Uri.parse('$baseUrl/api/collections'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': adminToken,
      },
      body: jsonEncode(collectionSchema),
    );

    if (createResponse.statusCode == 200 || createResponse.statusCode == 201) {
      print('✅ Products collection created!');
      final data = jsonDecode(createResponse.body);
      print('   ID: ${data['id']}');
      print('   Name: ${data['name']}');
    } else {
      print('⚠️  Status: ${createResponse.statusCode}');
      print('   Response: ${createResponse.body}');
      if (createResponse.body.contains('already exists')) {
        print('   Collection already exists!');
      }
    }

    print('\n✅ Setup complete!');
    print('📊 Admin Dashboard: $baseUrl/_/');
    print('🚀 Ready to seed data!');
  } catch (e) {
    print('❌ Error: $e');
  }
}
