import 'package:flutter/material.dart';

import '../../data/content/glossary_content.dart';

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = glossaryEntries.where((e) {
      final q = _query.toLowerCase();
      return q.isEmpty ||
          e.term.toLowerCase().contains(q) ||
          e.definition.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Glossary')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search terms',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final entry = filtered[index];
                  return ListTile(
                    title: Text(entry.term),
                    subtitle: Text(entry.definition),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
