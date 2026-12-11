import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/quote_widgets.dart';

/// Yêu thích cục bộ (FR-010). Câu đã thu hồi được giải thích, không hiển thị nội dung cũ.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _byOrder = false;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    var ids = s.favoriteIds;
    if (_byOrder) {
      final order = {for (final q in s.pack.quotes) q.id: q.order};
      ids = [...ids]..sort((a, b) => (order[a] ?? 1 << 30).compareTo(order[b] ?? 1 << 30));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yêu thích'),
        actions: [
          PopupMenuButton<bool>(
            icon: const Icon(Icons.sort),
            initialValue: _byOrder,
            onSelected: (v) => setState(() => _byOrder = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: false, child: Text('Mới lưu trước')),
              PopupMenuItem(value: true, child: Text('Theo thứ tự lời dạy')),
            ],
          ),
        ],
      ),
      body: ids.isEmpty
          ? const Center(child: Text('Chưa có lời dạy nào được lưu'))
          : ListView.separated(
              itemCount: ids.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final q = s.pack.byId(ids[i]);
                if (q != null) return QuoteTile(quote: q);
                return ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Lời dạy không còn trong kho'),
                  subtitle: const Text('Nội dung đã được thu hồi hoặc thay thế.'),
                  trailing: IconButton(
                    tooltip: 'Bỏ khỏi yêu thích',
                    icon: const Icon(Icons.close),
                    onPressed: () => s.toggleFavorite(ids[i]),
                  ),
                );
              },
            ),
    );
  }
}
