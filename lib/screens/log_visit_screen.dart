import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/visit_provider.dart';

class LogVisitScreen extends StatefulWidget {
  const LogVisitScreen({super.key});

  @override
  State<LogVisitScreen> createState() => _LogVisitScreenState();
}

class _LogVisitScreenState extends State<LogVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  String? _outcome;
  static const _outcomes = ['Interested', 'Not Interested', 'Follow-up Required', 'Sale Completed'];

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _outcome == null) return;
    try {
      await context.read<VisitProvider>().addVisit(shopName: _shopController.text, outcome: _outcome!, note: _noteController.text);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save visit. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VisitProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Log a visit')),
      body: SafeArea(child: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Visit details', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Your visit is saved on this device first.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        TextFormField(controller: _shopController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Shop name', hintText: 'Enter shop name', prefixIcon: Icon(Icons.storefront_outlined), border: OutlineInputBorder()), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a shop name' : null),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(initialValue: _outcome, decoration: const InputDecoration(labelText: 'Visit outcome', prefixIcon: Icon(Icons.fact_check_outlined), border: OutlineInputBorder()), items: _outcomes.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(), onChanged: (value) => setState(() => _outcome = value), validator: (value) => value == null ? 'Select an outcome' : null),
        const SizedBox(height: 18),
        TextFormField(controller: _noteController, minLines: 3, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Note (optional)', hintText: 'Add any useful details', alignLabelWithHint: true, border: OutlineInputBorder())),
        const SizedBox(height: 28),
        SizedBox(height: 52, child: FilledButton.icon(onPressed: provider.isSaving ? null : _save, icon: provider.isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined), label: Text(provider.isSaving ? 'Saving…' : 'Save visit'))),
      ]))),
    );
  }
}
