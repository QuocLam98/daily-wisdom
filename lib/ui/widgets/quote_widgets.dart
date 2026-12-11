import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../app_state.dart';

/// Thẻ nguyên văn + nguồn. Nguyên văn hiển thị đầy đủ trong app (DEC-CM-002).
class QuoteCard extends StatelessWidget {
  final Quote quote;
  final VoidCallback? onTap;
  const QuoteCard({super.key, required this.quote, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (quote.isPlaceholder) const PlaceholderNotice(),
              Text('“${quote.text}”', style: t.titleLarge?.copyWith(height: 1.4)),
              const SizedBox(height: 12),
              Text('— ${quote.author}', style: t.titleSmall),
              Text(quote.source, style: t.bodySmall),
              Row(
                children: [
                  Chip(label: Text(s.pack.topicName(quote.topic)), visualDensity: VisualDensity.compact),
                  const Spacer(),
                  IconButton(
                    tooltip: s.isFavorite(quote.id) ? 'Bỏ lưu' : 'Lưu yêu thích',
                    icon: Icon(s.isFavorite(quote.id) ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () => s.toggleFavorite(quote.id),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nhắc rõ dữ liệu mẫu – không được phát hành (Verified Content First).
class PlaceholderNotice extends StatelessWidget {
  const PlaceholderNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: c.errorContainer, borderRadius: BorderRadius.circular(8)),
      child: Text('DỮ LIỆU MẪU – chưa qua kiểm chứng, không phát hành',
          style: TextStyle(color: c.onErrorContainer, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class QuoteTile extends StatelessWidget {
  final Quote quote;
  const QuoteTile({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return ListTile(
      title: Text(quote.widgetExcerpt, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(s.pack.topicName(quote.topic)),
      trailing: s.isFavorite(quote.id) ? const Icon(Icons.bookmark, size: 18) : null,
      onTap: () => s.openQuote(quote.id),
    );
  }
}
