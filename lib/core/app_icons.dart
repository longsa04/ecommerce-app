import 'package:flutter/material.dart';

// The database stores a category icon as text, e.g. 'laptop_mac'.
// This map turns that text into a real Flutter icon.
// The admin dashboard will offer these same names as choices.
const Map<String, IconData> appIcons = {
  'sports_esports': Icons.sports_esports,
  'laptop_mac': Icons.laptop_mac,
  'desktop_windows': Icons.desktop_windows,
  'keyboard': Icons.keyboard,
  'mouse': Icons.mouse,
  'headset_mic': Icons.headset_mic,
  'cable': Icons.cable,
  'chair': Icons.chair,
  'videogame_asset': Icons.videogame_asset,
  'memory': Icons.memory,
  'storage': Icons.storage,
  'router': Icons.router,
  'speaker': Icons.speaker,
  'camera_alt': Icons.camera_alt,
  'phone_android': Icons.phone_android,
  'tablet_mac': Icons.tablet_mac,
  'watch': Icons.watch,
  'print': Icons.print,
  'category': Icons.category,
};

// Get the icon for a name. Unknown names show a default icon.
IconData iconFromName(String? name) {
  return appIcons[name] ?? Icons.category;
}
