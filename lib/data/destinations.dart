import 'package:flutter/material.dart';
import '../widgets/scenery.dart';

class Destination {
  const Destination(this.name, this.country, this.price, this.days, this.rating,
      this.style, this.skyTop, this.skyBottom, this.sun, this.seed);
  final String name, country;
  final int price, days, seed;
  final double rating;
  final SceneStyle style;
  final Color skyTop, skyBottom, sun;
}

/// Sample data. Swap for a real flights API (Amadeus, Duffel...).
const destinations = <Destination>[
  Destination('Santorini', 'Greece', 249, 5, 4.9, SceneStyle.sea, Color(0xFF2B1055), Color(0xFFFF7E5F), Color(0xFFFFD166), 1),
  Destination('Swiss Alps', 'Switzerland', 389, 7, 4.8, SceneStyle.mountains, Color(0xFF0F2027), Color(0xFF5B86E5), Color(0xFFFFE9A8), 2),
  Destination('Tokyo', 'Japan', 649, 9, 4.9, SceneStyle.city, Color(0xFF1B1146), Color(0xFFFF4E8A), Color(0xFFFFC857), 3),
  Destination('Bali', 'Indonesia', 529, 8, 4.7, SceneStyle.sea, Color(0xFF3A1C71), Color(0xFFFFAF7B), Color(0xFFFFF3B0), 4),
  Destination('New York', 'USA', 459, 4, 4.6, SceneStyle.city, Color(0xFF141E30), Color(0xFF7C5CFF), Color(0xFFFFD6A5), 5),
  Destination('Patagonia', 'Chile', 719, 10, 4.8, SceneStyle.mountains, Color(0xFF200122), Color(0xFF6F0000), Color(0xFFFFB347), 6),
];
