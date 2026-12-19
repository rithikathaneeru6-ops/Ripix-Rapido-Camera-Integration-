import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory session — persists across navigation, cleared on Sign Out.
class AppSession {
  AppSession._() {
    _loadMarketItems();
  }
  static final AppSession _i = AppSession._();
  static AppSession get instance => _i;

  // Role: 'customer' or 'photographer'
  final roleNotifier = ValueNotifier<String?>(null);
  String? get role => roleNotifier.value;
  set role(String? v) {
    roleNotifier.value = v;
    _saveRole(v);
  }

  Future<void> _saveRole(String? v) async {
    final prefs = await SharedPreferences.getInstance();
    if (v == null) {
      await prefs.remove('role');
    } else {
      await prefs.setString('role', v);
    }
  }

  // ── Profile notifiers ────────────────────────────────────────────
  final nameNotifier       = ValueNotifier<String>('');
  final imageUrlNotifier   = ValueNotifier<String>('');
  final imageBytesNotifier = ValueNotifier<Uint8List?>(null); // web-safe picked image
  final customerBookedNotifier = ValueNotifier<bool>(false);
  
  // Location
  final locationNotifier   = ValueNotifier<String>('');

  // Marketplace & Sales
  final marketItemsNotifier    = ValueNotifier<List<Map<String, dynamic>>>([]);
  final purchasedItemsNotifier = ValueNotifier<List<Map<String, dynamic>>>([]);
  final salesHistoryNotifier   = ValueNotifier<List<Map<String, dynamic>>>([]);

  DateTime? dob;

  String get name    => nameNotifier.value;
  set name(String v) => nameNotifier.value = v;

  String get imageUrl    => imageUrlNotifier.value;
  set imageUrl(String v) => imageUrlNotifier.value = v;

  int? get age {
    if (dob == null) return null;
    final now = DateTime.now();
    int y = now.year - dob!.year;
    if (now.month < dob!.month ||
        (now.month == dob!.month && now.day < dob!.day)) {
      y--;
    }
    return y;
  }

  // ── Marketplace Persistence ───────────────────────────────────────
  Future<void> _loadMarketItems() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('market_items');
    if (data != null) {
      try {
        final list = jsonDecode(data) as List;
        marketItemsNotifier.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
        debugPrint('AppSession: Loaded ${list.length} market items');
      } catch (e) {
        debugPrint('Error loading market items: $e');
      }
    }
  }

  Future<void> saveMarketItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('market_items', jsonEncode(marketItemsNotifier.value));
      debugPrint('AppSession: Saved ${marketItemsNotifier.value.length} market items');
    } catch (e) {
      debugPrint('Error saving market items: $e');
    }
  }

  // ── Theme ────────────────────────────────────────────────────────
  final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);
  bool get isDark => themeNotifier.value == ThemeMode.dark;
  void toggleTheme() =>
      themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;

  // ── Clear on Sign Out ────────────────────────────────────────────
  void clear() {
    roleNotifier.value       = null;
    nameNotifier.value       = '';
    imageUrlNotifier.value   = '';
    imageBytesNotifier.value = null;
    customerBookedNotifier.value = false;
    locationNotifier.value   = '';
    marketItemsNotifier.value = [];
    purchasedItemsNotifier.value = [];
    salesHistoryNotifier.value = [];
    dob                      = null;
    _saveRole(null);
  }
}
