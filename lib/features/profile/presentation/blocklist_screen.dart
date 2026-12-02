import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/localization/localization_extension.dart';
import '../../../core/widgets/app_state_widgets.dart';
import '../data/profile_repository.dart';

class BlocklistScreen extends StatefulWidget {
  const BlocklistScreen({super.key});

  @override
  State<BlocklistScreen> createState() => _BlocklistScreenState();
}

class _BlocklistScreenState extends State<BlocklistScreen> {
  late Future<List<String>> _ids;

  @override
  void initState() {
    super.initState();
    _ids = context.read<ProfileRepository>().getBlocklist();
  }

  Future<void> _remove(String id) async {
    final repository = context.read<ProfileRepository>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final current = await repository.getBlocklist();
      final updated = await repository.updateBlocklist(
        current.where((item) => item != id).toList(),
      );
      if (!mounted) return;
      setState(() => _ids = Future.value(updated));
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('profile_unblocked'))),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('setting_update_failed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('blocklist'))),
      body: FutureBuilder<List<String>>(
        future: _ids,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoading();
          }
          if (snapshot.hasError) {
            return AppErrorState(
              message: context.tr('settings_load_failed'),
              onRetry: () => setState(
                () => _ids = context.read<ProfileRepository>().getBlocklist(),
              ),
            );
          }
          final ids = snapshot.data ?? const <String>[];
          if (ids.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 48,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('blocklist_empty'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: ids.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final id = ids[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.errorContainer,
                    foregroundColor: colors.onErrorContainer,
                    child: const Icon(Icons.block_outlined),
                  ),
                  title: Text(id),
                  trailing: TextButton(
                    onPressed: () => _remove(id),
                    child: Text(context.tr('unblock')),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
