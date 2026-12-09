import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Baris ikon CRUD: First, Prev, Next, Last, Refresh, Tambah, Edit, Hapus, Cari.
class CrudToolbar extends StatelessWidget {
  final bool canPrev;
  final bool canNext;
  final bool hasData;
  final bool editing;
  final VoidCallback onFirst;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onLast;
  final VoidCallback onRefresh;
  final VoidCallback onAdd;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSearch;

  const CrudToolbar({
    super.key,
    required this.canPrev,
    required this.canNext,
    required this.hasData,
    required this.editing,
    required this.onFirst,
    required this.onPrev,
    required this.onNext,
    required this.onLast,
    required this.onRefresh,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onSearch,
  });

  Widget _btn(
    IconData icon,
    String tooltip,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 24),
      color: color,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = !editing;
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _btn(Icons.first_page, 'First', nav && canPrev ? onFirst : null),
            _btn(Icons.chevron_left, 'Prev', nav && canPrev ? onPrev : null),
            _btn(Icons.chevron_right, 'Next', nav && canNext ? onNext : null),
            _btn(Icons.last_page, 'Last', nav && canNext ? onLast : null),
            const SizedBox(width: 4),
            _btn(Icons.refresh, 'Refresh', nav ? onRefresh : null),
            _btn(
              Icons.add_circle,
              'Tambah',
              nav ? onAdd : null,
              color: context.appAccent,
            ),
            _btn(
              Icons.edit,
              'Edit',
              nav && hasData ? onEdit : null,
              color: const Color(0xFFF59E0B),
            ),
            _btn(
              Icons.delete,
              'Hapus',
              nav && hasData ? onDelete : null,
              color: const Color(0xFFE53935),
            ),
            _btn(Icons.search, 'Cari', nav ? onSearch : null),
          ],
        ),
      ),
    );
  }
}
