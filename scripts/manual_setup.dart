import 'dart:convert';
import 'package:http/http.dart' as http;

/// Manual setup script - simpler version
/// Assumes admin account exists with email: admin@example.com, password: admin123456
void main() async {
  print('🚀 Creating products collection...\n');

  const baseUrl = 'http://127.0.0.1:8090';
  const adminEmail = 'admin@example.com';
  const adminPassword = 'admin123456';

  try {
    // Authenticate
    print('🔐 Authenticating...');
    final authResponse = await http.post(
      Uri.parse('$baseUrl/api/admins/auth-with-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'identity': adminEmail,
        'password': adminPassword,
      }),
    );

    if (authResponse.statusCode != 200) {
      print('❌ Authentication failed! Status: ${authResponse.statusCode}');
      print('Response: ${authResponse.body}');
      print('\n💡 Please:');
      print('1. Visit http://127.0.0.1:8090/_/');
      print('2. Create admin with email: $adminEmail, password: $adminPassword');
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
    } else {
      print('⚠️  Status: ${createResponse.statusCode}');
      print('   Response: ${createResponse.body}');
      if (createResponse.body.contains('already exists')) {
        print('   Collection already exists - continuing...');
      }
    }

    print('\n✅ Setup complete!');
    print('📊 Admin Dashboard: $baseUrl/_/');
    print('🚀 Ready to seed data!');
  } catch (e) {
    print('❌ Error: $e');
  }
}
