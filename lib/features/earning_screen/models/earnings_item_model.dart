import 'package:flutter/material.dart';

class EarningItemModel {
  final int id;
  final String title;
  final Color color;

  EarningItemModel({
    required this.id,
    required this.title,
    required this.color,
  });

  static EarningItemModel ride = EarningItemModel(
    id: 1,
    title: "Ride",
    color: Color(0xFFD69B78).withOpacity(0.8),
  );
  static EarningItemModel delivery = EarningItemModel(
    id: 2,
    title: "Delivery",
    color: Color(0xFF09C4D0),
  );
  static EarningItemModel tips = EarningItemModel(
    id: 3,
    title: "Tips",
    color: Color(0xFFFCB321),
  );
  static EarningItemModel toll = EarningItemModel(
    id: 4,
    title: "Toll",
    color: Color(0xFFEBD3A4),
  );

  static final List<EarningItemModel> _items = [ride, delivery, tips, toll];

  // Public getter to access the private list
  static List<EarningItemModel> get items => _items;
}
