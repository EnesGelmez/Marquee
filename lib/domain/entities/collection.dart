import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Collection extends Equatable {
  final String       id;
  final String       name;
  final String?      description;
  final Color        color;
  final String       icon;
  final int          itemCount;
  final List<String> previewPosters;
  final DateTime     createdAt;
  final DateTime     updatedAt;
  final int          sortOrder;

  const Collection({
    required this.id,
    required this.name,
    this.description,
    required this.color,
    required this.icon,
    this.itemCount      = 0,
    this.previewPosters = const [],
    required this.createdAt,
    required this.updatedAt,
    this.sortOrder      = 0,
  });

  Collection copyWith({
    String?       name,
    String?       description,
    Color?        color,
    String?       icon,
    int?          itemCount,
    List<String>? previewPosters,
    DateTime?     updatedAt,
    int?          sortOrder,
  }) =>
      Collection(
        id:             id,
        name:           name            ?? this.name,
        description:    description     ?? this.description,
        color:          color           ?? this.color,
        icon:           icon            ?? this.icon,
        itemCount:      itemCount       ?? this.itemCount,
        previewPosters: previewPosters  ?? this.previewPosters,
        createdAt:      createdAt,
        updatedAt:      updatedAt       ?? this.updatedAt,
        sortOrder:      sortOrder       ?? this.sortOrder,
      );

  @override
  List<Object?> get props => [id, name, description, color, icon, itemCount, updatedAt];
}
