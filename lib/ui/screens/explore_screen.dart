import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/quote_widgets.dart';

/// Khám phá: danh sách, chủ đề, tìm có dấu/không dấu. Không đổi daily (DEC-PER-009).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';
  String? _topic;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final results = s.search(_query, topicId: _topic);
    return Scaffold(
      appBar: AppBar(title: const Text('Khám phá')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              hintText: 'Tìm lời dạy (có dấu hoặc không dấu)',
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final t in s.pack.topics)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(t.name),
                      selected: _topic == t.id,
                      onSelected: (v) => setState(() => _topic = v ? t.id : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('Không tìm thấy lời dạy phù hợp'))
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => QuoteTile(quote: results[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
