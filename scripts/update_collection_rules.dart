import 'dart:convert';
import 'package:http/http.dart' as http;

/// Script to update collection API rules for public access (development only)
void main() async {
  print('🔧 Updating products collection API rules...\n');

  const baseUrl = 'http://127.0.0.1:8090';
  const adminEmail = 'admin@example.com';
  const adminPassword = 'admin123456';

  try {
    // Authenticate as superuser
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

    // First, get the collection ID
    print('📋 Fetching products collection...');
    final getResponse = await http.get(
      Uri.parse('$baseUrl/api/collections'),
      headers: {
        'Authorization': adminToken,
      },
    );

    if (getResponse.statusCode != 200) {
      print('❌ Failed to fetch collections: ${getResponse.body}');
      return;
    }

    final collections = jsonDecode(getResponse.body);
    String? collectionId;

    for (var collection in collections['items']) {
      if (collection['name'] == 'products') {
        collectionId = collection['id'];
        break;
      }
    }

    if (collectionId == null) {
      print('❌ Products collection not found!');
      return;
    }

    print('✅ Found products collection (ID: $collectionId)\n');

    // Update the collection rules to allow public access
    print('🔓 Setting API rules to public access (development only)...');
    final updateData = {
      'listRule': '',
      'viewRule': '',
      'createRule': '',
      'updateRule': '',
      'deleteRule': '',
    };

    final updateResponse = await http.patch(
      Uri.parse('$baseUrl/api/collections/$collectionId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': adminToken,
      },
      body: jsonEncode(updateData),
    );

    if (updateResponse.statusCode == 200) {
      print('✅ API rules updated successfully!');
      print('   All CRUD operations are now publicly accessible.');
      print('\n⚠️  WARNING: These are open rules for development only!');
      print('   Do not use in production without proper authentication.');
    } else {
      print('❌ Failed to update rules: ${updateResponse.body}');
    }

    print('\n✅ Collection rules updated!');
    print('🚀 The Flutter app should now be able to fetch products!');
  } catch (e) {
    print('❌ Error: $e');
  }
}
