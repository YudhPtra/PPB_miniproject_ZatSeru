import 'package:flutter/material.dart';

class ElementModel {
  final int atomicNumber;
  final String symbol;
  final String name;
  final double atomicMass;
  final String group; // golongan
  final Color color;

  const ElementModel({
    required this.atomicNumber,
    required this.symbol,
    required this.name,
    required this.atomicMass,
    required this.group,
    required this.color,
  });
}