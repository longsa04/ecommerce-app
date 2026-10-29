import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

// Uploads product pictures to Supabase Storage (bucket 'product-images').
// Only admins are allowed to upload (see supabase/02_policies.sql).

const String imageBucket = 'product-images';

// Upload the image bytes and return its public web address.
Future<String> uploadProductImage(Uint8List bytes, String fileName) async {
  // Add the time to the name so two uploads never have the same name.
  // Also replace spaces and strange characters, which are not safe in a URL.
  final safeName = fileName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._-]'), '_');
  final path = 'uploads/${DateTime.now().millisecondsSinceEpoch}_$safeName';

  final storage = Supabase.instance.client.storage.from(imageBucket);
  await storage.uploadBinary(
    path,
    bytes,
    fileOptions: FileOptions(contentType: contentTypeFor(safeName)),
  );
  return storage.getPublicUrl(path);
}

// Tell the browser what kind of image it is.
String contentTypeFor(String fileName) {
  if (fileName.endsWith('.png')) return 'image/png';
  if (fileName.endsWith('.webp')) return 'image/webp';
  if (fileName.endsWith('.gif')) return 'image/gif';
  return 'image/jpeg';
}
