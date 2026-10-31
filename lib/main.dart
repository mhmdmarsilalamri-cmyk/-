import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/orders/presentation/cubit/active_orders_cubit.dart';

void main() {
  runApp(const WaselApp());
}

class WaselApp extends StatefulWidget {
  const WaselApp({super.key});

  @override
  State<WaselApp> createState() => _WaselAppState();
}

class _WaselAppState extends State<WaselApp> {
  ThemeMode _themeMode = ThemeMode.light;
  
  // تثبيت اللغة الافتراضية والوحيدة على العربية
  final Locale _locale = const Locale('ar');
  
  late final _router = AppRouter.create(
    onToggleTheme: () => setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    }),
    // تمرير دالة فارغة لكي لا يحدث خطأ إذا كان الراوتر يطلبها، مع إلغاء وظيفتها تماماً
    onToggleLocale: () {}, 
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ActiveOrdersCubit(),
    child: MaterialApp.router(
      title: 'wasel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: const [Locale('ar')], // دعم اللغة العربية فقط
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    ),
  );
}