import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/dio_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../stations/widgets/banner_list.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  List<Map<String, dynamic>> _banners = [];

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final response = await ref.read(dioProvider).get('/banners/profile');
      if (mounted) {
        setState(() {
          _banners = (response.data as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final isGuest = !auth.isAuthenticated;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        children: [
          if (_banners.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: BannerList(banners: _banners),
            ),
          if (isGuest) ...[
            ListTile(
              title: Text(l10n.guestMode),
              trailing: const Icon(Icons.person_outline),
            ),
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(l10n.login),
              onTap: () => context.go('/login'),
            ),
            const Divider(),
          ],
          if (!isGuest) ...[
            ListTile(
              title: Text(l10n.fuelJournal),
              onTap: () => context.push('/fuel-journal'),
            ),
            ListTile(
              title: Text(l10n.myCar),
              onTap: () => context.push('/cars'),
            ),
            ListTile(
              title: Text(l10n.statistics),
              onTap: () => context.push('/statistics'),
            ),
            ListTile(
              title: Text(l10n.activityCenter),
              onTap: () => context.push('/activity'),
            ),
            ListTile(
              title: Text(l10n.favorites),
              onTap: () => context.push('/favorites'),
            ),
            ListTile(
              title: Text(l10n.settings),
              onTap: () => context.push('/settings'),
            ),
            ListTile(
              title: Text(l10n.logout),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ],
      ),
    );
  }
}
