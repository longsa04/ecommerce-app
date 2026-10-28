import 'package:flutter/material.dart';

// =====================================================
// 2YN Specter - all app data lives in this one file.
// Later, if we use an API, only this file needs to change.
// =====================================================

// ---------- USER (demo login) ---------
String userName = 'Chris';
String userEmail = 'chris@gmail.com';
String userPassword = '123';

// ---------- CATEGORIES ---------
final listCategory = [
  {'name': 'Gaming Laptop', 'icon': Icons.sports_esports},
  {'name': 'Laptop', 'icon': Icons.laptop_mac},
  {'name': 'Monitor', 'icon': Icons.desktop_windows},
  {'name': 'Keyboard', 'icon': Icons.keyboard},
  {'name': 'Mouse', 'icon': Icons.mouse},
  {'name': 'Headset', 'icon': Icons.headset_mic},
  {'name': 'Accessories', 'icon': Icons.cable},
];

// ---------- PRODUCTS ---------
var products = [
  // ===== GAMING LAPTOP =====
  {
    'id': 1,
    'name': 'ASUS ROG Zephyrus G16 (RTX 5090)',
    'brand': 'ASUS',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/rog_zephyrus_g16_5090.jpg',
    'price': 4099.0,
    'specs': ['Intel Core Ultra 9 285H', '64GB RAM', '2TB PCIe SSD', 'RTX 5090 24GB', '16" 2.5K 240Hz OLED'],
    'description': 'Thin and powerful gaming laptop with a beautiful OLED screen and the top RTX 5090 graphics card.',
    'isPopular': true,
    'isNew': true,
  },
  {
    'id': 2,
    'name': 'ASUS ROG Zephyrus G16 (RTX 5070 Ti)',
    'brand': 'ASUS',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/rog_zephyrus_g16_5070ti.jpg',
    'price': 3499.0,
    'specs': ['Intel Core Ultra 9 386H', '32GB RAM', '1TB PCIe SSD', 'RTX 5070 Ti 12GB', '16" 2.5K 240Hz OLED'],
    'description': 'Slim gaming laptop with an OLED screen. Great for both gaming and work on the go.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 3,
    'name': 'ASUS TUF Gaming F16',
    'brand': 'ASUS',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/asus_tuf_f16.jpg',
    'price': 1759.0,
    'specs': ['Intel Core i7 14650HX', '16GB RAM', '1TB PCIe SSD', 'RTX 5070 8GB', '16" FHD+ 165Hz'],
    'description': 'Tough and affordable gaming laptop. Best value for students and new gamers.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 4,
    'name': 'ASUS ROG Strix G18',
    'brand': 'ASUS',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/rog_strix_g18.jpg',
    'price': 2999.0,
    'specs': ['Intel Core Ultra 9 290HX Plus', '16GB RAM', '1TB PCIe SSD', 'RTX 5070 Ti 12GB', '18" 2.5K 240Hz'],
    'description': 'Big 18-inch gaming laptop with a fast 240Hz screen for competitive games.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 5,
    'name': 'MSI Raider 18 HX AI',
    'brand': 'MSI',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/msi_raider_18_hx_ai.jpg',
    'price': 3399.0,
    'specs': ['Intel Core Ultra 9 275HX', '32GB RAM', '4TB PCIe SSD', 'RTX 5080 16GB', '18" UHD+ 120Hz'],
    'description': 'Powerful 18-inch gaming laptop with a huge 4TB storage for all your games.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 6,
    'name': 'MSI Raider 18 Max HX (RTX 5080)',
    'brand': 'MSI',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/msi_raider_18_max_5080.jpg',
    'price': 4199.0,
    'specs': ['Intel Core Ultra 9 290HX Plus', '32GB RAM', '2TB PCIe SSD', 'RTX 5080 16GB', '18" UHD+ 120Hz'],
    'description': 'High-end gaming laptop with a sharp UHD+ screen and RTX 5080 graphics.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 7,
    'name': 'MSI Raider 18 Max HX (RTX 5090)',
    'brand': 'MSI',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/msi_raider_18_max_5090.jpg',
    'price': 4999.0,
    'specs': ['Intel Core Ultra 9 290HX Plus', '64GB RAM', '2TB PCIe SSD', 'RTX 5090 24GB', '18" UHD+ 120Hz'],
    'description': 'The Raider with the strongest RTX 5090 graphics card and 64GB of memory.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 8,
    'name': 'MSI Stealth 18 HX',
    'brand': 'MSI',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/msi_stealth_18.jpg',
    'price': 4299.0,
    'specs': ['Intel Core Ultra 9 290HX Plus', '32GB RAM', '2TB PCIe SSD', 'RTX 5080 16GB', '18" UHD+ 120Hz'],
    'description': 'Clean and lightweight design with the power of a big gaming laptop.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 9,
    'name': 'MSI Titan 18 HX Dragon Edition',
    'brand': 'MSI',
    'category': 'Gaming Laptop',
    'image': 'assets/images/laptop/msi_titan_18_dragon.jpg',
    'price': 6899.0,
    'specs': ['Intel Core Ultra 9 290HX Plus', '96GB RAM', '4TB PCIe SSD', 'RTX 5090 24GB', '18" UHD+ 240Hz'],
    'description': 'The ultimate gaming laptop. Special Dragon Edition design with top-of-the-line parts.',
    'isPopular': true,
    'isNew': true,
  },

  // ===== LAPTOP =====
  {
    'id': 10,
    'name': 'ASUS ProArt P16',
    'brand': 'ASUS',
    'category': 'Laptop',
    'image': 'assets/images/laptop/asus_proart_p16.jpg',
    'price': 5999.0,
    'specs': ['AMD Ryzen AI 9 HX 370', '64GB RAM', '4TB PCIe SSD', 'RTX 5090 24GB', '16" 4K OLED Touch'],
    'description': 'Made for designers and video editors. 4K OLED touch screen with very accurate colors.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 11,
    'name': 'MacBook Pro 14 (M5)',
    'brand': 'Apple',
    'category': 'Laptop',
    'image': 'assets/images/laptop/macbook_pro_14_m5.jpg',
    'price': 3099.0,
    'specs': ['Apple M5', '32GB RAM', '4TB SSD', '14.2" Liquid Retina XDR'],
    'description': 'Compact and powerful MacBook with long battery life. Great for study and work.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 12,
    'name': 'MacBook Pro 14 (M5 Pro)',
    'brand': 'Apple',
    'category': 'Laptop',
    'image': 'assets/images/laptop/macbook_pro_14_m5_pro.jpg',
    'price': 3199.0,
    'specs': ['Apple M5 Pro', '48GB RAM', '1TB SSD', '14.2" Liquid Retina XDR'],
    'description': 'The 14-inch MacBook Pro with the faster M5 Pro chip for heavy apps.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 13,
    'name': 'MacBook Pro 16 (M4 Max)',
    'brand': 'Apple',
    'category': 'Laptop',
    'image': 'assets/images/laptop/macbook_pro_16_m4_max.jpg',
    'price': 3599.0,
    'specs': ['Apple M4 Max', '48GB RAM', '1TB SSD', '16.2" Liquid Retina XDR'],
    'description': 'Big screen MacBook with the M4 Max chip. Very strong for editing and coding.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 14,
    'name': 'MacBook Pro 16 (M5 Max, 36GB)',
    'brand': 'Apple',
    'category': 'Laptop',
    'image': 'assets/images/laptop/macbook_pro_16_m5_max_36gb.jpg',
    'price': 3999.0,
    'specs': ['Apple M5 Max', '36GB RAM', '2TB SSD', '16.2" Liquid Retina XDR'],
    'description': '16-inch MacBook Pro with the new M5 Max chip and 2TB of storage.',
    'isPopular': true,
    'isNew': true,
  },
  {
    'id': 15,
    'name': 'MacBook Pro 16 (M5 Max, 48GB)',
    'brand': 'Apple',
    'category': 'Laptop',
    'image': 'assets/images/laptop/macbook_pro_16_m5_max_48gb.jpg',
    'price': 4599.0,
    'specs': ['Apple M5 Max', '48GB RAM', '2TB SSD', '16.2" Liquid Retina XDR'],
    'description': 'The most powerful MacBook Pro here, with 48GB of memory for professional work.',
    'isPopular': false,
    'isNew': false,
  },

  // ===== MONITOR =====
  {
    'id': 16,
    'name': 'ROG Strix OLED XG32UCDS',
    'brand': 'ASUS',
    'category': 'Monitor',
    'image': 'assets/images/monitor/rog_strix_xg32ucds.jpg',
    'price': 999.0,
    'specs': ['32" 4K QD-OLED', '165Hz', '0.03 ms response', '99% DCI-P3, true 10-bit', 'USB Type-C'],
    'description': '32-inch 4K OLED gaming monitor with deep blacks and rich colors.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 17,
    'name': 'ROG Strix OLED XG32UCWMG',
    'brand': 'ASUS',
    'category': 'Monitor',
    'image': 'assets/images/monitor/rog_strix_xg32ucwmg.jpg',
    'price': 1049.0,
    'specs': ['32" 4K OLED', '4K @ 240Hz / FHD @ 480Hz', '0.03 ms response', '99% DCI-P3, true 10-bit', 'USB Type-C'],
    'description': 'Dual-mode monitor: 4K for beautiful games, or 480Hz for super fast esports.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 18,
    'name': 'ROG Strix OLED XG34WCDG',
    'brand': 'ASUS',
    'category': 'Monitor',
    'image': 'assets/images/monitor/rog_strix_xg34wcdg.jpg',
    'price': 1059.0,
    'specs': ['34" Curved OLED', '3440 x 1440', '175Hz', '0.03 ms response', '99.3% DCI-P3, true 10-bit'],
    'description': 'Ultra-wide curved OLED monitor that wraps the game around you.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 19,
    'name': 'ROG Swift OLED PG32UCDM',
    'brand': 'ASUS',
    'category': 'Monitor',
    'image': 'assets/images/monitor/rog_swift_pg32ucdm.jpg',
    'price': 1349.0,
    'specs': ['32" 4K QD-OLED', '240Hz', '0.03 ms response', '99% DCI-P3, true 10-bit', '90W USB Type-C'],
    'description': 'Premium 4K 240Hz OLED monitor. Charge your laptop with one Type-C cable.',
    'isPopular': true,
    'isNew': true,
  },
  {
    'id': 20,
    'name': 'ROG Swift OLED PG49WCD',
    'brand': 'ASUS',
    'category': 'Monitor',
    'image': 'assets/images/monitor/rog_swift_pg49wcd.jpg',
    'price': 1479.0,
    'specs': ['49" Curved QD-OLED', '5120 x 1440', '144Hz', '0.03 ms response', '90W USB Type-C'],
    'description': 'Huge 49-inch super ultra-wide monitor. Like having two screens in one.',
    'isPopular': false,
    'isNew': false,
  },

  // ===== KEYBOARD =====
  {
    'id': 21,
    'name': 'Razer BlackWidow V4 Pro 75%',
    'brand': 'Razer',
    'category': 'Keyboard',
    'image': 'assets/images/keyboard/razer_blackwidow_v4_pro_75.png',
    'price': 329.0,
    'specs': ['75% layout', 'Mechanical switches', 'Hot-swappable', 'Wireless', 'RGB lighting'],
    'description': 'Compact premium mechanical keyboard with wireless connection and RGB lights.',
    'isPopular': true,
    'isNew': true,
  },
  {
    'id': 22,
    'name': 'Glorious GMMK Pro (Prebuilt)',
    'brand': 'Glorious',
    'category': 'Keyboard',
    'image': 'assets/images/keyboard/glorious_gmmk_pro.png',
    'price': 299.0,
    'specs': ['75% layout', 'Aluminium case', 'Hot-swappable', 'Rotary knob', 'RGB lighting'],
    'description': 'Heavy aluminium mechanical keyboard, ready to use out of the box.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 23,
    'name': 'Glorious GMMK 3 Pro 100%',
    'brand': 'Glorious',
    'category': 'Keyboard',
    'image': 'assets/images/keyboard/glorious_gmmk3_pro_100.png',
    'price': 309.0,
    'specs': ['Full-size 100% layout', 'Hot-swappable', 'Number pad', 'RGB lighting'],
    'description': 'Full-size mechanical keyboard with number pad. Good for work and gaming.',
    'isPopular': false,
    'isNew': true,
  },

  // ===== MOUSE =====
  {
    'id': 24,
    'name': 'Razer Basilisk V3 Pro 35K',
    'brand': 'Razer',
    'category': 'Mouse',
    'image': 'assets/images/mouse/razer_basilisk_v3_pro.png',
    'price': 179.0,
    'specs': ['35K DPI sensor', 'Wireless', 'Ergonomic shape', 'RGB lighting'],
    'description': 'Comfortable ergonomic gaming mouse with lots of buttons and a very precise sensor.',
    'isPopular': true,
    'isNew': true,
  },
  {
    'id': 25,
    'name': 'Razer DeathAdder V3 HyperSpeed',
    'brand': 'Razer',
    'category': 'Mouse',
    'image': 'assets/images/mouse/razer_deathadder_v3_hyperspeed.png',
    'price': 119.0,
    'specs': ['Wireless', 'Lightweight', 'Ergonomic shape'],
    'description': 'Light and fast wireless mouse made for esports players.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 26,
    'name': 'Logitech G Pro 2 Wireless',
    'brand': 'Logitech',
    'category': 'Mouse',
    'image': 'assets/images/mouse/logitech_g_pro_2_wireless.png',
    'price': 119.0,
    'specs': ['Wireless', 'Ambidextrous shape', 'Lightweight'],
    'description': 'The newest G Pro wireless mouse. Works for both left and right hand.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 27,
    'name': 'Logitech G Pro Wireless',
    'brand': 'Logitech',
    'category': 'Mouse',
    'image': 'assets/images/mouse/logitech_g_pro_wireless.png',
    'price': 99.0,
    'specs': ['Wireless', 'Ambidextrous shape', 'Lightweight'],
    'description': 'Classic wireless gaming mouse loved by pro players.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 28,
    'name': 'Logitech G Pro X Superlight',
    'brand': 'Logitech',
    'category': 'Mouse',
    'image': 'assets/images/mouse/logitech_g_pro_x_superlight.png',
    'price': 109.0,
    'specs': ['Wireless', 'Ultra lightweight', 'Simple design'],
    'description': 'Super light wireless mouse for fast aiming in shooting games.',
    'isPopular': false,
    'isNew': false,
  },

  // ===== HEADSET =====
  {
    'id': 29,
    'name': 'SteelSeries Arctis Nova Pro Omni',
    'brand': 'SteelSeries',
    'category': 'Headset',
    'image': 'assets/images/headset/steelseries_arctis_nova_pro_omni.png',
    'price': 399.0,
    'specs': ['Wireless', 'Active noise cancelling', 'Multi-device'],
    'description': 'Premium wireless headset that connects to many devices at the same time.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 30,
    'name': 'SteelSeries Arctis Nova Pro Wireless',
    'brand': 'SteelSeries',
    'category': 'Headset',
    'image': 'assets/images/headset/steelseries_arctis_nova_pro_wireless.png',
    'price': 385.0,
    'specs': ['Wireless', 'Active noise cancelling', 'Swappable battery'],
    'description': 'High-end wireless headset with two batteries, so you never run out of power.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 31,
    'name': 'Razer BlackShark V2',
    'brand': 'Razer',
    'category': 'Headset',
    'image': 'assets/images/headset/razer_blackshark_v2.png',
    'price': 89.0,
    'specs': ['Wired', 'Detachable microphone', 'Lightweight'],
    'description': 'Affordable esports headset with clear sound and a good microphone.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 32,
    'name': 'Razer Kraken V4',
    'brand': 'Razer',
    'category': 'Headset',
    'image': 'assets/images/headset/razer_kraken_v4.png',
    'price': 199.0,
    'specs': ['Wireless', 'RGB lighting', 'Comfortable ear cushions'],
    'description': 'Wireless gaming headset with RGB lights and soft cushions for long sessions.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 33,
    'name': 'Razer Kraken V4 Pro',
    'brand': 'Razer',
    'category': 'Headset',
    'image': 'assets/images/headset/razer_kraken_v4_pro.png',
    'price': 419.0,
    'specs': ['Wireless', 'Haptic feedback', 'Control hub', 'RGB lighting'],
    'description': 'Feel the game with haptic vibration. Comes with a control hub on your desk.',
    'isPopular': false,
    'isNew': true,
  },

  // ===== ACCESSORIES =====
  {
    'id': 34,
    'name': 'Apple Magic Trackpad (Black)',
    'brand': 'Apple',
    'category': 'Accessories',
    'image': 'assets/images/accessories/apple_magic_trackpad_black.jpg',
    'price': 170.0,
    'specs': ['Multi-Touch surface', 'Wireless', 'Rechargeable'],
    'description': 'Large wireless trackpad in black. Perfect partner for a Mac.',
    'isPopular': true,
    'isNew': false,
  },
  {
    'id': 35,
    'name': 'CommScope CAT6 UTP Cable 305m',
    'brand': 'CommScope',
    'category': 'Accessories',
    'image': 'assets/images/accessories/commscope_cat6_cable_305m.jpg',
    'price': 160.0,
    'specs': ['CAT6 UTP', '24AWG solid copper', '305m box', 'Blue'],
    'description': 'Original network cable box for building office or home networks.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 36,
    'name': 'Jabra PanaCast 50',
    'brand': 'Jabra',
    'category': 'Accessories',
    'image': 'assets/images/accessories/jabra_panacast_50.jpg',
    'price': 1579.0,
    'specs': ['Video conference camera', 'Wide field of view', 'Built-in microphones'],
    'description': 'Smart video bar for meeting rooms. Everyone in the room can be seen and heard.',
    'isPopular': false,
    'isNew': true,
  },
  {
    'id': 37,
    'name': 'Jabra PanaCast MS',
    'brand': 'Jabra',
    'category': 'Accessories',
    'image': 'assets/images/accessories/jabra_panacast_ms.jpg',
    'price': 560.0,
    'specs': ['Webcam', 'Certified for Microsoft Teams', 'Plug and play'],
    'description': 'Meeting webcam made for Microsoft Teams. Just plug in and start.',
    'isPopular': false,
    'isNew': false,
  },
  {
    'id': 38,
    'name': 'Logitech Rally Plus',
    'brand': 'Logitech',
    'category': 'Accessories',
    'image': 'assets/images/accessories/logitech_rally_plus.jpg',
    'price': 2700.0,
    'specs': ['Ultra-HD conference camera', 'Automatic camera control', 'Speakers and mic pods'],
    'description': 'Complete conference system for big meeting rooms.',
    'isPopular': false,
    'isNew': false,
  },
];

// ---------- CART, FAVORITE, ORDERS ---------
// These lists start empty and change while the app is running.
var cartItems = []; // each item looks like: {'product': product, 'qty': 1}
var favoriteItems = []; // list of products
var orders = []; // list of finished orders

// ---------- HELPER FUNCTIONS ---------

// Show a price like "$ 1759.00"
String formatPrice(dynamic price) {
  return '\$ ${(price as double).toStringAsFixed(2)}';
}

// Is this product in the favorite list?
bool isFavorite(dynamic product) {
  return favoriteItems.contains(product);
}

// Add to favorite, or remove if it is already there
void toggleFavorite(dynamic product) {
  if (isFavorite(product)) {
    favoriteItems.remove(product);
  } else {
    favoriteItems.add(product);
  }
}

// Add a product to the cart. If it is already there, just increase qty.
void addToCart(dynamic product, int qty) {
  for (var item in cartItems) {
    if (item['product'] == product) {
      item['qty'] = item['qty'] + qty;
      return;
    }
  }
  cartItems.add({'product': product, 'qty': qty});
}

// Total price of everything in the cart
double cartTotal() {
  double total = 0;
  for (var item in cartItems) {
    total = total + (item['product']['price'] as double) * item['qty'];
  }
  return total;
}

// Total number of items in the cart (for the badge)
int cartCount() {
  int count = 0;
  for (var item in cartItems) {
    count = count + (item['qty'] as int);
  }
  return count;
}

// Products marked as popular (for the Home page)
List getPopularProducts() {
  var result = [];
  for (var product in products) {
    if (product['isPopular'] == true) {
      result.add(product);
    }
  }
  return result;
}

// Products marked as new (for the Home page)
List getNewProducts() {
  var result = [];
  for (var product in products) {
    if (product['isNew'] == true) {
      result.add(product);
    }
  }
  return result;
}
