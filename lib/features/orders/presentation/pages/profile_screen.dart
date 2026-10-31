import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب المستخدم'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Center(
              child: CircleAvatar(
                radius: 45,
                child: Icon(Icons.person, size: 50),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'محمد مارسيل',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              '309 436 770 967+',
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 35),
            
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('طلباتي السابقة'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('العناوين المحفوظة'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            
            const Spacer(),

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                side: BorderSide(color: scheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: Icon(Icons.admin_panel_settings, color: scheme.primary),
              label: const Text('دخول المدير (إدارة المتاجر)'),
              onPressed: () {
                context.push('/admin-stores');
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}