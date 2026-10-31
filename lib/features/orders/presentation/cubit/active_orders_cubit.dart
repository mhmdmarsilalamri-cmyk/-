import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/offer.dart';
import '../../domain/models/order.dart';
import 'active_orders_state.dart';

class ActiveOrdersCubit extends Cubit<ActiveOrdersState> {
  ActiveOrdersCubit() : super(const ActiveOrdersState());

  void addOrder(Order order) {
    if (state.orders.any((existing) => existing.id == order.id)) {
      _fail('An order with this ID already exists.');
      return;
    }

    emit(state.copyWith(orders: [...state.orders, order], clearError: true));
  }

  void addOffer(Offer offer) {
    final orderIndex = state.orders.indexWhere(
      (order) => order.id == offer.orderId,
    );
    if (orderIndex == -1) {
      _fail('The order for this offer was not found.');
      return;
    }
    if (state.orders[orderIndex].status != OrderStatus.pending) {
      _fail('Offers can only be submitted for pending orders.');
      return;
    }
    if (state.offers.any((existing) => existing.id == offer.id)) {
      _fail('An offer with this ID already exists.');
      return;
    }
    if (state.offers.any(
      (existing) =>
          existing.orderId == offer.orderId &&
          existing.courierId == offer.courierId &&
          existing.status == OfferStatus.pending,
    )) {
      _fail('This courier already has a pending offer for the order.');
      return;
    }

    emit(state.copyWith(offers: [...state.offers, offer], clearError: true));
  }

  void acceptOffer({required String orderId, required String offerId}) {
    final orderIndex = state.orders.indexWhere((order) => order.id == orderId);
    final offerIndex = state.offers.indexWhere(
      (offer) => offer.id == offerId && offer.orderId == orderId,
    );
    if (orderIndex == -1 || offerIndex == -1) {
      _fail('The order or offer was not found.');
      return;
    }
    if (state.orders[orderIndex].status != OrderStatus.pending ||
        state.offers[offerIndex].status != OfferStatus.pending) {
      _fail('This offer can no longer be accepted.');
      return;
    }

    final now = DateTime.now();
    final updatedOrders = [...state.orders];
    updatedOrders[orderIndex] = state.orders[orderIndex].copyWith(
      status: OrderStatus.accepted,
      acceptedOfferId: offerId,
      updatedAt: now,
    );
    final updatedOffers = state.offers
        .map(
          (offer) =>
              offer.orderId == orderId && offer.status == OfferStatus.pending
              ? offer.copyWith(
                  status: offer.id == offerId
                      ? OfferStatus.accepted
                      : OfferStatus.declined,
                )
              : offer,
        )
        .toList(growable: false);

    emit(
      state.copyWith(
        orders: updatedOrders,
        offers: updatedOffers,
        clearError: true,
      ),
    );
  }

  void updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) {
    final index = state.orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      _fail('The order was not found.');
      return;
    }

    final order = state.orders[index];
    if (!_canTransition(order.status, status)) {
      _fail('The requested order status transition is not allowed.');
      return;
    }

    final updatedOrders = [...state.orders];
    updatedOrders[index] = order.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    emit(state.copyWith(orders: updatedOrders, clearError: true));
  }

  bool _canTransition(OrderStatus current, OrderStatus next) =>
      switch (current) {
        OrderStatus.pending => next == OrderStatus.cancelled,
        OrderStatus.accepted =>
          next == OrderStatus.pickedUp || next == OrderStatus.cancelled,
        OrderStatus.pickedUp => next == OrderStatus.delivered,
        OrderStatus.delivered || OrderStatus.cancelled => false,
      };

  void _fail(String message) {
    emit(state.copyWith(errorMessage: message));
  }
}
