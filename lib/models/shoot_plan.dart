import 'package:flutter/material.dart';

/// Immutable data model for a Ripix shoot plan.
class ShootPlan {
  final String id;
  final String name;
  final String duration;
  final String tagline;
  final String price;
  final IconData icon;

  const ShootPlan({
    required this.id,
    required this.name,
    required this.duration,
    required this.tagline,
    required this.price,
    required this.icon,
  });

  /// The three offered tiers — names per user spec.
  static const List<ShootPlan> all = [
    ShootPlan(
      id: 'quick',
      name: 'QUICK SESSION',
      duration: '15 mins',
      tagline: 'Quick portrait or product capture',
      price: '₹299',
      icon: Icons.flash_on_outlined,
    ),
    ShootPlan(
      id: 'standard',
      name: 'STANDARD',
      duration: '1 hour',
      tagline: 'Roam, explore & capture the magic',
      price: '₹799',
      icon: Icons.camera_alt_outlined,
    ),
    ShootPlan(
      id: 'portfolio',
      name: 'PORTFOLIO',
      duration: '3 hours',
      tagline: 'Full creative shoot — every whisker perfect',
      price: '₹1,999',
      icon: Icons.workspace_premium_outlined,
    ),
  ];
}
