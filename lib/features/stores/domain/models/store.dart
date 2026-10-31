import 'package:equatable/equatable.dart';

import '../../../../core/models/address.dart';

class Store extends Equatable {
  const Store({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.address,
    required this.isOpen,
    this.description,
    this.imageUrl,
    this.rating,
  });

  final String id;
  final String name;
  final String categoryId;
  final Address address;
  final bool isOpen;
  final String? description;
  final String? imageUrl;
  final double? rating;

  factory Store.fromJson(Map<String, dynamic> json) => Store(
    id: json['id'] as String,
    name: json['name'] as String,
    categoryId: json['categoryId'] as String,
    address: Address.fromJson(
      Map<String, dynamic>.from(json['address'] as Map),
    ),
    isOpen: json['isOpen'] as bool,
    description: json['description'] as String?,
    imageUrl: json['imageUrl'] as String?,
    rating: (json['rating'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'categoryId': categoryId,
    'address': address.toJson(),
    'isOpen': isOpen,
    'description': description,
    'imageUrl': imageUrl,
    'rating': rating,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    categoryId,
    address,
    isOpen,
    description,
    imageUrl,
    rating,
  ];
}
