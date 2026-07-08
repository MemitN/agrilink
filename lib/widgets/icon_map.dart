import 'package:flutter/material.dart';

/// Maps the logical icon keys stored in models to Material icons.
/// Keeping this mapping out of the model layer means models stay
/// presentation-agnostic.
IconData iconFor(String key) {
  switch (key) {
    case 'wheat':
      return Icons.grass;
    case 'house':
      return Icons.cottage_outlined;
    case 'bird':
      return Icons.flutter_dash;
    case 'carrot':
      return Icons.eco_outlined;
    case 'leaf':
      return Icons.eco;
    case 'map_pin':
      return Icons.place_outlined;
    case 'plant':
      return Icons.local_florist_outlined;
    case 'warehouse':
      return Icons.warehouse_outlined;
    case 'basket':
      return Icons.shopping_basket_outlined;
    default:
      return Icons.circle_outlined;
  }
}
