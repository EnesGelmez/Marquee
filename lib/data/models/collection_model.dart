import 'package:flutter/material.dart';
import '../../domain/entities/collection.dart';

class CollectionModel {
  final String       id;
  final String       name;
  final String?      description;
  final int          colorValue;
  final String       icon;
  final int          createdAtMs;
  final int          updatedAtMs;
  final int          sortOrder;
  final int          itemCount;
  final List<String> previewPosters;

  const CollectionModel({
    required this.id,
    required this.name,
    this.description,
    required this.colorValue,
    required this.icon,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.sortOrder,
    this.itemCount      = 0,
    this.previewPosters = const [],
  });

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    final raw = map['preview_posters'] as String?;
    final posters = raw != null && raw.isNotEmpty
        ? raw.split('|').where((p) => p.isNotEmpty).toList()
        : <String>[];
    return CollectionModel(
      id:             map['id'] as String,
      name:           map['name'] as String,
      description:    map['description'] as String?,
      colorValue:     map['color_value'] as int,
      icon:           map['icon'] as String,
      createdAtMs:    map['created_at'] as int,
      updatedAtMs:    map['updated_at'] as int,
      sortOrder:      map['sort_order'] as int,
      itemCount:      (map['item_count'] as int?) ?? 0,
      previewPosters: posters,
    );
  }

  Map<String, dynamic> toMap() => {
        'id':          id,
        'name':        name,
        'description': description,
        'color_value': colorValue,
        'icon':        icon,
        'created_at':  createdAtMs,
        'updated_at':  updatedAtMs,
        'sort_order':  sortOrder,
      };

  factory CollectionModel.fromEntity(Collection entity) => CollectionModel(
        id:           entity.id,
        name:         entity.name,
        description:  entity.description,
        colorValue:   entity.color.toARGB32(),
        icon:         entity.icon,
        createdAtMs:  entity.createdAt.millisecondsSinceEpoch,
        updatedAtMs:  entity.updatedAt.millisecondsSinceEpoch,
        sortOrder:    entity.sortOrder,
      );

  Collection toEntity() => Collection(
        id:             id,
        name:           name,
        description:    description,
        color:          Color(colorValue),
        icon:           icon,
        itemCount:      itemCount,
        previewPosters: previewPosters,
        createdAt:   DateTime.fromMillisecondsSinceEpoch(createdAtMs),
        updatedAt:   DateTime.fromMillisecondsSinceEpoch(updatedAtMs),
        sortOrder:   sortOrder,
      );
}
