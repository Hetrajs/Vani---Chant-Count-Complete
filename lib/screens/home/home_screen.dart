import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/mantra.dart';
import '../../providers/mantra_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/mantra_card.dart';
import '../../widgets/stats_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mantrasAsync = ref.watch(mantraListProvider);

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        backgroundColor: AppColors.bgCream,
        title: Row(
          children: [
            Text(
              AppConstants.omSymbol,
              style: TextStyle(
                fontSize: 22,
                color: AppColors.primary,
                fontFamily: 'NotoSerifDevanagari',
              ),
            ),
            const SizedBox(width: 8),
            Text('Vani', style: AppTextStyles.appName),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, size: 26),
            color: AppColors.primary,
            tooltip: 'Add Mantra',
            onPressed: () => context.push(AppRoutes.addMantra),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: mantrasAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'Could not load mantras.\n$e',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
        ),
        data: (mantras) {
          if (mantras.isEmpty) return _EmptyState();
          return Column(
            children: [
              const StatsBar(),
              Expanded(child: _MantraList(mantras: mantras)),
            ],
          );
        },
      ),
      bottomNavigationBar: _BottomBar(),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('📿', style: TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No mantras yet',
              style: AppTextStyles.heading2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first mantra to begin\nyour spiritual practice.',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: () => context.push(AppRoutes.addMantra),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Mantra'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mantra List ───────────────────────────────────────────────────────────────

class _MantraList extends ConsumerWidget {
  const _MantraList({required this.mantras});
  final List<Mantra> mantras;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(mantraListProvider.notifier).refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: mantras.length,
        separatorBuilder: (_, i) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final mantra = mantras[i];
          return MantraCard(
            mantra: mantra,
            onTap: () => ctx.push(AppRoutes.preSession, extra: mantra.id),
            onLongPress: () => _showActionSheet(ctx, ref, mantra),
          );
        },
      ),
    );
  }

  void _showActionSheet(
    BuildContext context,
    WidgetRef ref,
    Mantra mantra,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _MantraActionSheet(
        mantra: mantra,
        onEdit: () {
          Navigator.of(ctx).pop();
          context.push(AppRoutes.editMantra, extra: mantra);
        },
        onDelete: () async {
          Navigator.of(ctx).pop();
          final confirmed = await _confirmDelete(context, mantra.name);
          if (confirmed == true) {
            await ref.read(mantraListProvider.notifier).delete(mantra.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${mantra.name}" deleted')),
              );
            }
          }
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Mantra?'),
        content: Text(
          '"$name" and all its session history will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Bar ────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      padding: EdgeInsets.only(
        left: 32,
        right: 32,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.history),
            icon: const Icon(Icons.history_outlined, size: 20),
            label: const Text('History'),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined, size: 20),
            label: const Text('Settings'),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Action Sheet ──────────────────────────────────────────────────────────────

class _MantraActionSheet extends StatelessWidget {
  const _MantraActionSheet({
    required this.mantra,
    required this.onEdit,
    required this.onDelete,
  });

  final Mantra mantra;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              mantra.name,
              style: AppTextStyles.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit Mantra'),
            onTap: onEdit,
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.error),
            title: Text(
              'Delete Mantra',
              style: TextStyle(color: AppColors.error),
            ),
            onTap: onDelete,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
