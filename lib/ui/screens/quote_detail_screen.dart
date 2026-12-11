import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/quote_widgets.dart';

/// Chi tiết: nguyên văn, nguồn truy vết; bối cảnh/giải thích tách riêng (DEC-CM-012).
class QuoteDetailScreen extends StatelessWidget {
  final String quoteId;
  const QuoteDetailScreen({super.key, required this.quoteId});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = s.pack.byId(quoteId);
    final t = Theme.of(context).textTheme;

    if (q == null) {
      // Widget/thông báo cũ trỏ tới câu đã thu hồi -> giải thích và điều hướng hợp lệ.
      final replacement = s.pack.replacements[quoteId];
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Lời dạy không còn khả dụng', style: t.titleLarge),
              const SizedBox(height: 8),
              const Text('Nội dung này đã được thu hồi hoặc thay thế trong bản cập nhật kho nội dung.'),
              const SizedBox(height: 24),
              if (replacement != null && s.pack.byId(replacement) != null)
                FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed('/quote', arguments: replacement),
                  child: const Text('Xem nội dung thay thế'),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Về lời dạy hôm nay'),
              ),
            ],
          ),
        ),
      );
    }

    final next = s.nextAfter(q.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          QuoteCard(quote: q),
          const SizedBox(height: 16),
          _Section(title: 'Nguồn', body: [q.source, if (q.sourceLocator.isNotEmpty) q.sourceLocator, if (q.date != null) 'Thời gian: ${q.date}'].join('\n')),
          if (q.tags.isNotEmpty)
            Wrap(spacing: 6, children: [for (final tag in q.tags) Chip(label: Text('#$tag'))]),
          if (q.context != null) _Section(title: 'Bối cảnh', body: q.context!),
          if (q.explanation != null) _Section(title: 'Giải thích (đã duyệt)', body: q.explanation!),
          if (q.event != null) _Section(title: 'Sự kiện', body: q.event!),
          const Divider(height: 32),
          if (next != null)
            ListTile(
              leading: const Icon(Icons.arrow_forward),
              title: const Text('Đọc tiếp'),
              subtitle: Text(next.widgetExcerpt, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.of(context).pushReplacementNamed('/quote', arguments: next.id),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(body),
        ],
      ),
    );
  }
}
