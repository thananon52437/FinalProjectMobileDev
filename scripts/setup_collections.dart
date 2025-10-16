import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Setup script to create Pocketbase collections programmatically
/// This script creates the 'products' collection with all required fields
///
/// Steps:
/// 1. Create admin account (via CLI if possible)
/// 2. Authenticate as admin
/// 3. Create the products collection with schema
///
/// Usage:
///   dart run scripts/setup_collections.dart
void main() async {
  print('🚀 Starting Pocketbase collection setup...\n');

  const baseUrl = 'http://127.0.0.1:8090';
  const adminEmail = 'admin@example.com';
  const adminPassword = 'admin123456';

  try {
    // Step 1: Create admin account (if not exists)
    print('📝 Step 1: Setting up admin account...');
    try {
      final adminResult = await Process.run(
        'pocketbase/pocketbase.exe',
        ['superuser', 'upsert', adminEmail, adminPassword],
        workingDirectory: Directory.current.path,
      );
      if (adminResult.exitCode == 0) {
        print('✅ Admin account created/updated successfully');
      } else {
        print('⚠️  Admin account may already exist or error occurred');
        print('   ${adminResult.stderr}');
      }
    } catch (e) {
      print('⚠️  Could not create admin via CLI: $e');
      print('   Please create admin manually via the dashboard');
    }

    // Step 2: Authenticate as admin
    print('\n🔐 Step 2: Authenticating as admin...');
    final authResponse = await http.post(
      Uri.parse('$baseUrl/api/admins/auth-with-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'identity': adminEmail,
        'password': adminPassword,
      }),
    );

    if (authResponse.statusCode != 200) {
      print('❌ Authentication failed!');
      print('   Please create an admin account first by visiting:');
      print('   $baseUrl/_/');
      print('   Use email: $adminEmail, password: $adminPassword');
      exit(1);
    }

    final authData = jsonDecode(authResponse.body);
    final adminToken = authData['token'];
    print('✅ Authentication successful!');

    // Step 3: Create products collection
    print('\n📦 Step 3: Creating products collection...');

    final collectionSchema = {
      'name': 'products',
      'type': 'base',
      'schema': [
        {
          'name': 'name',
          'type': 'text',
          'required': true,
          'options': {
            'min': 1,
            'max': 200,
          }
        },
        {
          'name': 'description',
          'type': 'text',
          'required': false,
          'options': {
            'max': 1000,
          }
        },
        {
          'name': 'price',
          'type': 'number',
          'required': true,
          'options': {
            'min': 0,
          }
        },
        {
          'name': 'category',
          'type': 'select',
          'required': true,
          'options': {
            'maxSelect': 1,
            'values': [
              'Electronics',
              'Clothing',
              'Food',
              'Books',
              'Other',
            ]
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
          'options': {
            'max': 500,
          }
        },
      ],
      'listRule': '', // Empty string allows public access (for dev)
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
      print('✅ Products collection created successfully!');
      final collectionData = jsonDecode(createResponse.body);
      print('   Collection ID: ${collectionData['id']}');
    } else if (createResponse.statusCode == 400) {
      // Collection might already exist
      print('⚠️  Collection may already exist');
      print('   Response: ${createResponse.body}');
    } else {
      print('❌ Failed to create collection');
      print('   Status: ${createResponse.statusCode}');
      print('   Response: ${createResponse.body}');
      exit(1);
    }

    print('\n✅ Setup completed successfully!');
    print('\n📊 You can now access:');
    print('   - Admin Dashboard: $baseUrl/_/');
    print('   - API Endpoint: $baseUrl/api/collections/products/records');
    print('\n💡 Next steps:');
    print('   1. Run the seed_data.dart script to populate test data');
    print('   2. Start the Flutter app to test CRUD operations');

  } catch (e) {
    print('❌ Error: $e');
    exit(1);
  }
}
