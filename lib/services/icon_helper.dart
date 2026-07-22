import 'package:flutter/material.dart';

/// Fungsi pembantu untuk mengonversi codePoint menjadi IconData konstan statis.
/// Ini dilakukan untuk mencegah kegagalan build/run akibat fitur Icon Tree Shaking.
IconData getIconFromCodePoint(int codePoint) {
  if (codePoint == Icons.restaurant.codePoint) {
    return Icons.restaurant;
  } else if (codePoint == Icons.bolt.codePoint) {
    return Icons.bolt;
  } else if (codePoint == Icons.water_drop.codePoint) {
    return Icons.water_drop;
  } else if (codePoint == Icons.arrow_downward.codePoint) {
    return Icons.arrow_downward;
  } else if (codePoint == Icons.shopping_bag.codePoint) {
    return Icons.shopping_bag;
  } else if (codePoint == Icons.directions_car.codePoint) {
    return Icons.directions_car;
  } else if (codePoint == Icons.phone_android.codePoint) {
    return Icons.phone_android;
  } else if (codePoint == Icons.arrow_upward.codePoint) {
    return Icons.arrow_upward;
  } else {
    return Icons.receipt; // Ikon default jika tidak ada kecocokan
  }
}
