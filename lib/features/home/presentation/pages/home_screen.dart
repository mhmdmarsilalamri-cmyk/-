import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/models/address.dart';
import '../../../orders/domain/models/order.dart';
import '../../../orders/presentation/cubit/active_orders_cubit.dart';
import '../../../orders/presentation/cubit/active_orders_state.dart';
import '../../../stores/domain/models/store.dart';
import '../../../stores/data/store_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onToggleTheme,
    required this.onToggleLocale,
    super.key,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLocale;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  int _selectedCategory = -1;
  
  String _selectedCity = 'لحج، الحوطة';

  static const _categories = [
    (label: 'بقالة', icon: Icons.local_grocery_store_outlined),
    (label: 'مطاعم', icon: Icons.restaurant_outlined),
    (label: 'صيدلية', icon: Icons.medical_services_outlined),
    (label: 'إلكترونيات', icon: Icons.devices_outlined), 
  ];

  List<Store> get _stores {
    return StoreManager.sharedStores.map((item) {
      return Store(
        id: 'store-${item['name']?.toLowerCase().replaceAll(' ', '-')}',
        name: item['name'] ?? '',
        categoryId: item['category'] ?? 'groceries',
        address: const Address(
          label: 'المتجر',
          addressLine: 'الشارع العام',
          city: 'لحج',
          countryCode: 'YE',
        ),
        isOpen: true,
        description: 'متجر مشارك معتمد',
        rating: 4.8,
      );
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // دالة إظهار قائمة اختيار المدينة والمحافظة (مصححة وخالية من الأخطاء)
  void _showLocationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'اختر مدينة التوصيل',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: StoreManager.sharedLocations.length,
                    itemBuilder: (context, index) {
                      final loc = StoreManager.sharedLocations[index];
                      final displayLocation = '${loc['governorate']}، ${loc['city']}';
                      return ListTile(
                        leading: const Icon(Icons.location_on, color: Colors.red),
                        title: Text(displayLocation),
                        onTap: () {
                          setState(() {
                            _selectedCity = displayLocation;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    
    final visibleStores = _stores.where((store) {
      final matchesQuery = _query.isEmpty ||
          store.name.toLowerCase().contains(_query.toLowerCase()) ||
          (store.description?.toLowerCase().contains(_query.toLowerCase()) ?? false);

      bool matchesCategory = true;
      if (_selectedCategory != -1) {
        final selectedLabel = _categories[_selectedCategory].label;
        final storeCat = store.categoryId.toLowerCase().trim();

        if (selectedLabel == 'مطاعم') {
          matchesCategory = storeCat == 'restaurants' || storeCat == 'مطاعم';
        } else if (selectedLabel == 'بقالة') {
          matchesCategory = storeCat == 'groceries' || storeCat == 'بقالة';
        } else if (selectedLabel == 'صيدلية') {
          matchesCategory = storeCat == 'pharmacy' || storeCat == 'صيدلية';
        } else if (selectedLabel == 'إلكترونيات') {
          matchesCategory = storeCat == 'electronics' || storeCat == 'إلكترونيات';
        } else {
          matchesCategory = storeCat == selectedLabel.toLowerCase();
        }
      }

      return matchesQuery && matchesCategory;
    }).toList(growable: false);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.near_me_rounded,
                                  color: scheme.onPrimary,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Text(
                                strings.text('brand'),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: strings.text('theme'),
                                onPressed: widget.onToggleTheme,
                                icon: Icon(
                                  theme.brightness == Brightness.dark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  context.push('/profile');
                                },
                                borderRadius: BorderRadius.circular(19),
                                child: const CircleAvatar(
                                  radius: 19,
                                  child: Icon(Icons.person_outline_rounded),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          
                          // زر اختيار الموقع
                          InkWell(
                            onTap: () => _showLocationBottomSheet(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    strings.text('deliver_to'),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedCity,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.keyboard_arrow_down, size: 18),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          Text(
                            strings.text('greeting'),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() => _query = value),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: strings.text('search'),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: MaterialLocalizations.of(context)
                                          .deleteButtonTooltip,
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                            ),
                          ),
                          
                          // بانر "أي شيء ومن أي مكان"
                          const SizedBox(height: 26),
                          _AnyItemBanner(
                            onTap: () => context.push('/custom-order'),
                            title: strings.text('any_item'),
                            subtitle: strings.text('any_item_detail'),
                            buttonLabel: strings.text('make_request'),
                          ),

                          // قسم "اكتشاف الأقسام"
                          const SizedBox(height: 26),
                          _SectionHeading(title: strings.text('categories')),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final spacing = constraints.maxWidth < 380
                                  ? 9.0
                                  : 14.0;
                              final itemWidth =
                                  (constraints.maxWidth - spacing * 3) / 4;
                              return Row(
                                children: List.generate(_categories.length, (
                                  index,
                                ) {
                                  final category = _categories[index];
                                  final selected = _selectedCategory == index;
                                  final colors = [
                                    const Color(0xFFDCEFEA),
                                    const Color(0xFFFFE6D8),
                                    const Color(0xFFE1EAF8),
                                    const Color(0xFFF5E7C9),
                                  ];
                                  return Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      end: index == _categories.length - 1
                                          ? 0
                                          : spacing,
                                    ),
                                    child: SizedBox(
                                      width: itemWidth,
                                      child: _CategoryButton(
                                        label: strings.text(category.label),
                                        icon: category.icon,
                                        color: colors[index],
                                        selected: selected,
                                        onTap: () => setState(
                                          () => _selectedCategory = (_selectedCategory == index) ? -1 : index,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),

                          const SizedBox(height: 26),
                          BlocBuilder<ActiveOrdersCubit, ActiveOrdersState>(
                            builder: (context, state) {
                              if (state.activeOrders.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              final order = state.activeOrders.first;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: _ActiveOrderBanner(
                                  order: order,
                                  onTap: () =>
                                      context.push('/tracking/${order.id}'),
                                ),
                              );
                            },
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _SectionHeading(
                                  title: strings.text('nearby'),
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() {
                                  _selectedCategory = -1;
                                  _searchController.clear();
                                  _query = '';
                                }),
                                child: Text(strings.text('see_all')),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                        ],
                      ),
                    ),
                  ),
                  if (visibleStores.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Center(child: Text(strings.text('search'))),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                      sliver: SliverList.separated(
                        itemCount: visibleStores.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _StoreTile(
                          store: visibleStores[index],
                          onTap: () => context.push(
                            Uri(
                              path: '/custom-order',
                              queryParameters: {
                                'store': visibleStores[index].name,
                              },
                            ).toString(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (index) {
            if (index == 1) context.push('/custom-order');
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore_rounded),
              label: strings.text('browse'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.add_shopping_cart_outlined),
              label: strings.text('request_tab'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800),
  );
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                  border: selected
                      ? Border.all(color: scheme.primary, width: 2)
                      : null,
                ),
                child: Icon(icon, color: const Color(0xFF263B38), size: 25),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnyItemBanner extends StatelessWidget {
  const _AnyItemBanner({
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
  });

  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: const Color(0xFF123D39),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const Key('create-order'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.tonalIcon(
                      onPressed: onTap,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: Text(buttonLabel),
                      style: FilledButton.styleFrom(
                        foregroundColor: const Color(0xFF123D39),
                        backgroundColor: const Color(0xFFD8F06A),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: scheme.secondary.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(
                  Icons.delivery_dining_rounded,
                  size: 32,
                  color: Color(0xFFFFC5A8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.store, required this.onTap});

  final Store store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: (store.categoryId == 'restaurants' || store.categoryId == 'مطاعم')
                      ? const Color(0xFFFFE6D8)
                      : (store.categoryId == 'pharmacy' || store.categoryId == 'صيدلية')
                      ? const Color(0xFFE1EAF8)
                      : const Color(0xFFDCEFEA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  (store.categoryId == 'restaurants' || store.categoryId == 'مطاعم')
                      ? Icons.restaurant_rounded
                      : (store.categoryId == 'pharmacy' || store.categoryId == 'صيدلية')
                      ? Icons.medical_services_outlined
                      : Icons.storefront_outlined,
                  color: const Color(0xFF263B38),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.description ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFE29A2D),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          store.rating?.toStringAsFixed(1) ?? '4.8',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '20–35 ${AppStrings.of(context).text('minutes')}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final status = switch (order.status) {
      OrderStatus.pending => strings.text('status_pending'),
      OrderStatus.accepted => strings.text('status_accepted'),
      OrderStatus.pickedUp => strings.text('status_pickedUp'),
      OrderStatus.delivered => strings.text('status_delivered'),
      OrderStatus.cancelled => strings.text('status_cancelled'),
    };
    return ListTile(
      tileColor: Theme.of(context).colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      leading: const Icon(Icons.receipt_long_outlined),
      title: Text(order.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(status),
      trailing: const Icon(Icons.arrow_forward_rounded),
      onTap: onTap,
    );
  }
}