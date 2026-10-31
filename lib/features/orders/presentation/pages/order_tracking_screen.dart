import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/models/offer.dart';
import '../../domain/models/order.dart';
import '../cubit/active_orders_cubit.dart';
import '../cubit/active_orders_state.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ActiveOrdersCubit, ActiveOrdersState>(
        builder: (context, state) {
          Order? order;
          for (final candidate in state.orders) {
            if (candidate.id == orderId) {
              order = candidate;
              break;
            }
          }
          if (order == null) return const _MissingOrderView();
          return _TrackingContent(
            order: order,
            offers: state.offersForOrder(orderId),
          );
        },
      );
}

class _TrackingContent extends StatelessWidget {
  const _TrackingContent({required this.order, required this.offers});

  final Order order;
  final List<Offer> offers;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCourierAssigned =
        order.status == OrderStatus.accepted ||
        order.status == OrderStatus.pickedUp ||
        order.status == OrderStatus.delivered;
    final statusText = switch (order.status) {
      OrderStatus.pending => strings.text('status_pending'),
      OrderStatus.accepted => strings.text('status_accepted'),
      OrderStatus.pickedUp => strings.text('status_pickedUp'),
      OrderStatus.delivered => strings.text('status_delivered'),
      OrderStatus.cancelled => strings.text('status_cancelled'),
    };
    final detailText = switch (order.status) {
      OrderStatus.pending => strings.text('pending_detail'),
      OrderStatus.accepted => strings.text('accepted_detail'),
      OrderStatus.pickedUp => strings.text('picked_detail'),
      OrderStatus.delivered => strings.text('delivered_detail'),
      OrderStatus.cancelled => strings.text('cancelled_detail'),
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(strings.text('tracking')),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 18),
            child: Center(
              child: Text(
                '${strings.text('order_id')} #${order.id.substring(order.id.length > 6 ? order.id.length - 6 : 0)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            children: [
              Text(
                strings.text('tracking_title'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                detailText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              _MapPlaceholder(
                isDark: theme.brightness == Brightness.dark,
                mapLabel: strings.text('map_placeholder'),
                liveLabel: strings.text('map_preview'),
                detail: strings.text('map_detail'),
                assigned: isCourierAssigned,
              ),
              const SizedBox(height: 20),
              _StatusTimeline(status: order.status),
              if (order.status == OrderStatus.pending) ...[
                const SizedBox(height: 24),
                _OffersSection(offers: offers, order: order),
              ],
              if (isCourierAssigned) ...[
                const SizedBox(height: 22),
                _CourierCard(order: order),
              ],
              const SizedBox(height: 22),
              _AddressRow(
                icon: Icons.storefront_outlined,
                title: strings.text('pickup'),
                address: order.pickup.addressLine,
                color: scheme.secondary,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 20),
                child: Container(
                  height: 22,
                  width: 1,
                  color: scheme.outlineVariant,
                ),
              ),
              _AddressRow(
                icon: Icons.location_on_outlined,
                title: strings.text('dropoff'),
                address: order.dropoff.addressLine,
                color: scheme.primary,
              ),
              if (order.status == OrderStatus.pending ||
                  order.status == OrderStatus.accepted) ...[
                const SizedBox(height: 20),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => _cancelOrder(context),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(strings.text('cancel')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _cancelOrder(BuildContext context) {
    context.read<ActiveOrdersCubit>().updateOrderStatus(
      orderId: order.id,
      status: OrderStatus.cancelled,
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({
    required this.isDark,
    required this.mapLabel,
    required this.liveLabel,
    required this.detail,
    required this.assigned,
  });

  final bool isDark;
  final String mapLabel;
  final String liveLabel;
  final String detail;
  final bool assigned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 232,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _MapPainter(isDark: isDark)),
            PositionedDirectional(
              top: 13,
              start: 13,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: scheme.secondary),
                    const SizedBox(width: 6),
                    Text(
                      liveLabel,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 14,
              start: 14,
              end: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      assigned
                          ? Icons.delivery_dining_rounded
                          : Icons.route_rounded,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        detail,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (assigned)
              Align(
                alignment: const Alignment(0.1, -0.05),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 8),
                    ],
                  ),
                  child: Icon(
                    Icons.delivery_dining_rounded,
                    color: scheme.onPrimary,
                  ),
                ),
              )
            else
              Align(
                alignment: const Alignment(-0.15, -0.04),
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: scheme.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..color = isDark ? const Color(0xFF263330) : const Color(0xFFE7EEE2);
    canvas.drawRect(Offset.zero & size, background);

    final blockPaint = Paint()
      ..color = isDark ? const Color(0xFF30423D) : const Color(0xFFD8E5D5);
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 4; column++) {
        final left = column * size.width / 3.6 + (row.isEven ? 0 : 13);
        final top = row * 80.0 - 20;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, top, size.width / 5.2, 45),
            const Radius.circular(9),
          ),
          blockPaint,
        );
      }
    }

    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF455650) : const Color(0xFFF7F5E9)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final road = Path()
      ..moveTo(-20, size.height * 0.7)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.58,
        size.width * 0.4,
        size.height * 0.8,
        size.width * 0.62,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.33,
        size.width * 0.9,
        size.height * 0.5,
        size.width + 20,
        size.height * 0.2,
      );
    canvas.drawPath(road, roadPaint);

    final routePaint = Paint()
      ..color = const Color(0xFF087E75)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final route = Path()
      ..moveTo(size.width * 0.18, size.height * 0.69)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.62,
        size.width * 0.4,
        size.height * 0.8,
        size.width * 0.57,
        size.height * 0.62,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.46,
        size.width * 0.76,
        size.height * 0.4,
        size.width * 0.86,
        size.height * 0.34,
      );
    canvas.drawPath(route, routePaint);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labels = [
      strings.text('status_pending'),
      strings.text('status_accepted'),
      strings.text('status_pickedUp'),
      strings.text('status_delivered'),
    ];
    final currentIndex = switch (status) {
      OrderStatus.pending => 0,
      OrderStatus.accepted => 1,
      OrderStatus.pickedUp => 2,
      OrderStatus.delivered => 3,
      OrderStatus.cancelled => -1,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  status == OrderStatus.cancelled
                      ? strings.text('status_cancelled')
                      : labels[currentIndex],
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (status == OrderStatus.pending)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: List.generate(labels.length, (index) {
              final complete = currentIndex >= index;
              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: complete
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (index != labels.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: currentIndex > index
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(labels.length, (index) {
              final isLast = index == labels.length - 1;
              return Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: isLast ? 0 : 3),
                  child: Text(
                    labels[index],
                    textAlign: index == 0
                        ? TextAlign.start
                        : isLast
                        ? TextAlign.end
                        : TextAlign.center,
                    maxLines: 2,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: currentIndex >= index
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                      fontWeight: currentIndex == index
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _OffersSection extends StatelessWidget {
  const _OffersSection({required this.offers, required this.order});

  final List<Offer> offers;
  final Order order;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.text('offers'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        if (offers
            .where((offer) => offer.status == OfferStatus.pending)
            .isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              strings.text('no_offers'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...offers
              .where((offer) => offer.status == OfferStatus.pending)
              .map(
                (offer) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OfferTile(offer: offer, order: order),
                ),
              ),
      ],
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({required this.offer, required this.order});

  final Offer offer;
  final Order order;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Icon(Icons.person_outline, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.courierId,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text('${offer.estimatedMinutes} ${strings.text('minutes')}'),
              ],
            ),
          ),
          Text(
            '${(offer.amountMinor / 100).toStringAsFixed(2)} ${offer.currencyCode}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: strings.text('accept'),
            onPressed: () => context.read<ActiveOrdersCubit>().acceptOffer(
              orderId: order.id,
              offerId: offer.id,
            ),
            icon: const Icon(Icons.check_rounded),
          ),
        ],
      ),
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = context.watch<ActiveOrdersCubit>().state;
    Offer? acceptedOffer;
    for (final offer in state.offers) {
      if (offer.id == order.acceptedOfferId) {
        acceptedOffer = offer;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: scheme.secondaryContainer,
            child: Icon(Icons.person_outline_rounded, color: scheme.secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.text('courier'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  acceptedOffer?.courierId ?? strings.text('courier_name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: strings.text('chat'),
            onPressed: () => _showContactMessage(context),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
          IconButton(
            tooltip: strings.text('call'),
            onPressed: () => _showContactMessage(context),
            icon: const Icon(Icons.call_outlined),
          ),
        ],
      ),
    );
  }

  void _showContactMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.of(context).text('contact_unavailable')),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.icon,
    required this.title,
    required this.address,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String address;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ],
  );
}

class _MissingOrderView extends StatelessWidget {
  const _MissingOrderView();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(strings.text('tracking')),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long_outlined, size: 42),
              const SizedBox(height: 12),
              Text(strings.text('order_missing'), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/'),
                child: Text(strings.text('back_home')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
