import 'package:equatable/equatable.dart';

import '../../domain/models/offer.dart';
import '../../domain/models/order.dart';

class ActiveOrdersState extends Equatable {
  const ActiveOrdersState({
    this.orders = const [],
    this.offers = const [],
    this.errorMessage,
  });

  final List<Order> orders;
  final List<Offer> offers;
  final String? errorMessage;

  List<Order> get activeOrders => List.unmodifiable(
    orders.where(
      (order) =>
          order.status != OrderStatus.delivered &&
          order.status != OrderStatus.cancelled,
    ),
  );

  List<Offer> offersForOrder(String orderId) =>
      List.unmodifiable(offers.where((offer) => offer.orderId == orderId));

  ActiveOrdersState copyWith({
    List<Order>? orders,
    List<Offer>? offers,
    String? errorMessage,
    bool clearError = false,
  }) => ActiveOrdersState(
    orders: List.unmodifiable(orders ?? this.orders),
    offers: List.unmodifiable(offers ?? this.offers),
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [orders, offers, errorMessage];
}
