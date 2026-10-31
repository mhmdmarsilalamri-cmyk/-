import 'package:equatable/equatable.dart';

enum OfferStatus { pending, accepted, declined, withdrawn }

class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.orderId,
    required this.courierId,
    required this.amountMinor,
    required this.currencyCode,
    required this.estimatedMinutes,
    required this.status,
    required this.createdAt,
    this.message,
  }) : assert(amountMinor >= 0),
       assert(estimatedMinutes >= 0);

  final String id;
  final String orderId;
  final String courierId;
  final int amountMinor;
  final String currencyCode;
  final int estimatedMinutes;
  final OfferStatus status;
  final DateTime createdAt;
  final String? message;

  Offer copyWith({OfferStatus? status}) => Offer(
    id: id,
    orderId: orderId,
    courierId: courierId,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    estimatedMinutes: estimatedMinutes,
    status: status ?? this.status,
    createdAt: createdAt,
    message: message,
  );

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
    id: json['id'] as String,
    orderId: json['orderId'] as String,
    courierId: json['courierId'] as String,
    amountMinor: json['amountMinor'] as int,
    currencyCode: json['currencyCode'] as String,
    estimatedMinutes: json['estimatedMinutes'] as int,
    status: OfferStatus.values.byName(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    message: json['message'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderId': orderId,
    'courierId': courierId,
    'amountMinor': amountMinor,
    'currencyCode': currencyCode,
    'estimatedMinutes': estimatedMinutes,
    'status': status.name,
    'createdAt': createdAt.toIso8601String(),
    'message': message,
  };

  @override
  List<Object?> get props => [
    id,
    orderId,
    courierId,
    amountMinor,
    currencyCode,
    estimatedMinutes,
    status,
    createdAt,
    message,
  ];
}
