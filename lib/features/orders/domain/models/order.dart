import 'package:equatable/equatable.dart';

import '../../../../core/models/address.dart';

enum OrderKind { storePurchase, customErrand }

enum OrderStatus { pending, accepted, pickedUp, delivered, cancelled }

class Order extends Equatable {
  Order({
    required this.id,
    required this.customerId,
    required this.title,
    required this.description,
    required this.kind,
    required this.pickup,
    required this.dropoff,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.storeId,
    this.acceptedOfferId,
    List<String> imageUrls = const [],
  }) : imageUrls = List.unmodifiable(imageUrls);

  final String id;
  final String customerId;
  final String title;
  final String description;
  final OrderKind kind;
  final Address pickup;
  final Address dropoff;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? storeId;
  final String? acceptedOfferId;
  final List<String> imageUrls;

  Order copyWith({
    OrderStatus? status,
    DateTime? updatedAt,
    String? acceptedOfferId,
  }) => Order(
    id: id,
    customerId: customerId,
    title: title,
    description: description,
    kind: kind,
    pickup: pickup,
    dropoff: dropoff,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    storeId: storeId,
    acceptedOfferId: acceptedOfferId ?? this.acceptedOfferId,
    imageUrls: imageUrls,
  );

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    customerId: json['customerId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    kind: OrderKind.values.byName(json['kind'] as String),
    pickup: Address.fromJson(Map<String, dynamic>.from(json['pickup'] as Map)),
    dropoff: Address.fromJson(
      Map<String, dynamic>.from(json['dropoff'] as Map),
    ),
    status: OrderStatus.values.byName(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    storeId: json['storeId'] as String?,
    acceptedOfferId: json['acceptedOfferId'] as String?,
    imageUrls: List<String>.from(json['imageUrls'] as List? ?? const []),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerId': customerId,
    'title': title,
    'description': description,
    'kind': kind.name,
    'pickup': pickup.toJson(),
    'dropoff': dropoff.toJson(),
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'storeId': storeId,
    'acceptedOfferId': acceptedOfferId,
    'imageUrls': imageUrls,
  };

  @override
  List<Object?> get props => [
    id,
    customerId,
    title,
    description,
    kind,
    pickup,
    dropoff,
    status,
    createdAt,
    updatedAt,
    storeId,
    acceptedOfferId,
    imageUrls,
  ];
}
