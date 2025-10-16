import 'package:pocketbase/pocketbase.dart';

/// Setup using Pocketbase Dart SDK
void main() async {
  print('🚀 Creating products collection with SDK...\n');

  final pb = PocketBase('http://127.0.0.1:8090');

  try {
    // Authenticate admin
    print('🔐 Authenticating...');
    await pb.admins.authWithPassword('admin@example.com', 'admin123456');
    print('✅ Authenticated!\n');

    // Create collection via SDK
    print('📦 Creating products collection...');

    final collectionData = {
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

    final collection = await pb.collections.create(body: collectionData);
    print('✅ Collection created!');
    print('   ID: ${collection.id}');
    print('   Name: ${collection.name}');

    print('\n✅ Setup complete!');
    print('🚀 Ready to seed data!');
  } catch (e) {
    print('❌ Error: $e');
    if (e.toString().contains('already exists')) {
      print('   Collection already exists - that\'s OK!');
    }
  }
}
