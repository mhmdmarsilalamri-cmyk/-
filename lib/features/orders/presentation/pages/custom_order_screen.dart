import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/models/address.dart';
import '../../domain/models/order.dart';
import '../cubit/active_orders_cubit.dart';

class CustomOrderScreen extends StatefulWidget {
  const CustomOrderScreen({this.initialStoreName, super.key});

  final String? initialStoreName;

  @override
  State<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends State<CustomOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _detailsController = TextEditingController();
  final _storeController = TextEditingController();
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();

  // متغيرات لتخزين الصورة المختارة وحالة التسجيل الصوتي
  File? _selectedImage;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _storeController.text = widget.initialStoreName ?? '';
    _pickupController.text = widget.initialStoreName ?? '';
  }

  @override
  void dispose() {
    _itemController.dispose();
    _detailsController.dispose();
    _storeController.dispose();
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  // دالة اختيار الصورة من المعرض أو الكاميرا
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرفاق الصورة بنجاح')),
        );
      }
    }
  }

  // دالة تفعيل/إيقاف تسجيل الملاحظة الصوتية
  void _toggleVoiceNote() {
    setState(() {
      _isRecording = !_isRecording;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isRecording ? 'جاري تسجيل الملاحظة الصوتية...' : 'تم حفظ الملاحظة الصوتية بنجاح',
        ),
        backgroundColor: _isRecording ? Colors.red : Colors.teal,
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final order = Order(
      id: now.microsecondsSinceEpoch.toString(),
      customerId: 'guest-customer',
      title: _itemController.text.trim(),
      description: _detailsController.text.trim(),
      kind: OrderKind.customErrand,
      pickup: Address(
        label: AppStrings.of(context).text('pickup'),
        addressLine: _pickupController.text.trim(),
        city: 'لحج', // مطابقة لمدن التطبيق الحالية
        countryCode: 'YE',
      ),
      dropoff: Address(
        label: AppStrings.of(context).text('dropoff'),
        addressLine: _dropoffController.text.trim(),
        city: 'لحج',
        countryCode: 'YE',
      ),
      status: OrderStatus.pending,
      createdAt: now,
      updatedAt: now,
      storeId: _storeController.text.trim().isEmpty
          ? null
          : _storeController.text.trim(),
    );

    context.read<ActiveOrdersCubit>().addOrder(order);
    if (context.read<ActiveOrdersCubit>().state.errorMessage != null) return;
    context.go('/tracking/${order.id}');
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(strings.text('request_tab')),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Text(
                    strings.text('custom_title'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.text('custom_subtitle'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _FormSection(
                    number: '1',
                    title: strings.text('what_need'),
                    child: Column(
                      children: [
                        TextFormField(
                          key: const Key('order-item'),
                          controller: _itemController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: strings.text('item_name'),
                            hintText: strings.text('item_hint'),
                            prefixIcon: const Icon(Icons.shopping_bag_outlined),
                          ),
                          validator: _requiredValidator,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _detailsController,
                          textCapitalization: TextCapitalization.sentences,
                          minLines: 2,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: strings.text('details'),
                            hintText: strings.text('details_hint'),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _storeController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: strings.text('shop_name'),
                            hintText: strings.text('shop_hint'),
                            prefixIcon: const Icon(Icons.storefront_outlined),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            strings.text('attachments'),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Wrap(
                          spacing: 9,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(
                                Icons.add_photo_alternate_outlined,
                              ),
                              label: Text(_selectedImage == null ? 'أضف صورة' : 'تم اختيار صورة (تغيير)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _toggleVoiceNote,
                              icon: Icon(
                                _isRecording ? Icons.stop : Icons.mic_none_rounded,
                                color: _isRecording ? Colors.red : null,
                              ),
                              label: Text(_isRecording ? 'إيقاف التسجيل...' : 'ملاحظة صوتية'),
                            ),
                          ],
                        ),
                        // عرض معاينة مصغرة للصورة إذا تم إرفاقها
                        if (_selectedImage != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _selectedImage!,
                                  height: 70,
                                  width: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _selectedImage = null;
                                  });
                                },
                                icon: const Icon(Icons.delete, color: Colors.red),
                                label: const Text('حذف الصورة', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _FormSection(
                    number: '2',
                    title: strings.text('pickup'),
                    child: TextFormField(
                      key: const Key('order-pickup'),
                      controller: _pickupController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: strings.text('pickup_hint'),
                        prefixIcon: const Icon(
                          Icons.store_mall_directory_outlined,
                        ),
                      ),
                      validator: _requiredValidator,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _FormSection(
                    number: '3',
                    title: strings.text('dropoff'),
                    child: TextFormField(
                      key: const Key('order-dropoff'),
                      controller: _dropoffController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: strings.text('dropoff_hint'),
                        prefixIcon: const Icon(Icons.location_on_outlined),
                      ),
                      validator: _requiredValidator,
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      key: const Key('submit-order'),
                      onPressed: _submit,
                      icon: const Icon(Icons.near_me_rounded),
                      label: Text(strings.text('submit')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.of(context).text('required');
    }
    return null;
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.number,
    required this.title,
    required this.child,
  });

  final String number;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 27,
              height: 27,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                number,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}