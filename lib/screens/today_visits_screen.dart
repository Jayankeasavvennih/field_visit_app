import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/visit_provider.dart';
import '../widgets/visit_card.dart';
import 'log_visit_screen.dart';

class TodayVisitsScreen extends StatelessWidget {
  const TodayVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VisitProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today’s visits'),
        actions: [IconButton(tooltip: 'Retry synchronization', onPressed: provider.isSyncing ? null : provider.retrySync, icon: provider.isSyncing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.sync))],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(provider.error!), const SizedBox(height: 12), FilledButton(onPressed: provider.refresh, child: const Text('Try again'))]))
              : provider.visits.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.storefront_outlined, size: 56, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 16), Text('No visits recorded today', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), const Text('Log your first shop visit to get started.', textAlign: TextAlign.center)])))
                  : RefreshIndicator(onRefresh: provider.refresh, child: ListView(padding: const EdgeInsets.all(16), children: [Text('${provider.visits.length} ${provider.visits.length == 1 ? 'visit' : 'visits'} today', style: Theme.of(context).textTheme.titleSmall), const SizedBox(height: 12), ...provider.visits.map((visit) => VisitCard(visit: visit))])),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LogVisitScreen())), icon: const Icon(Icons.add), label: const Text('Log visit')),
    );
  }
}
