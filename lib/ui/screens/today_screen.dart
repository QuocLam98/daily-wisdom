import 'package:flutter/material.dart';

import '../../data/content_updater.dart';
import '../app_state.dart';
import '../widgets/quote_widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = s.todayQuote;
    return Scaffold(
      appBar: AppBar(title: const Text('Hôm nay')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (s.pendingUpdate != null) _UpdateBanner(offer: s.pendingUpdate!),
          Text(s.today.displayVi, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          QuoteCard(quote: q, onTap: () => s.openQuote(q.id)),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => s.openQuote(q.id),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('Xem nguồn và giải thích'),
          ),
        ],
      ),
    );
  }
}

/// Thông báo cập nhật trong app trước, người dùng xác nhận (DEC-NTF-016, DEC-DS-007).
class _UpdateBanner extends StatelessWidget {
  final UpdateOffer offer;
  const _UpdateBanner({required this.offer});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.system_update_alt),
        title: Text('Có nội dung mới (${offer.contentVersion})'),
        subtitle: Text('${offer.quoteCount} lời dạy · ${(offer.sizeBytes / 1024).toStringAsFixed(0)} KB'),
        trailing: FilledButton(
          onPressed: () async {
            await s.applyUpdate();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật nội dung')));
            }
          },
          child: const Text('Cập nhật'),
        ),
      ),
    );
  }
}
