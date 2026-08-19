import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/watchlist.dart';

/// Horizontal selector for the user's watchlists.
class WatchlistTabBar extends StatelessWidget {
  const WatchlistTabBar({
    super.key,
    required this.watchlists,
    required this.selectedId,
    required this.onSelected,
    required this.onCreate,
  });

  final List<Watchlist> watchlists;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: watchlists.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          if (index == watchlists.length) {
            return ActionChip(
              onPressed: onCreate,
              avatar: const Icon(Icons.add, size: 16),
              label: const Text('New'),
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.border),
            );
          }
          final Watchlist watchlist = watchlists[index];
          final bool isSelected = watchlist.id == selectedId;
          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onSelected(watchlist.id),
            label: Text(
              '${watchlist.name}  ${watchlist.symbols.length}',
              style: AppTextStyles.caption.copyWith(
                fontSize: 13,
                color: isSelected ? AppColors.background : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            showCheckmark: false,
            backgroundColor: AppColors.surface,
            selectedColor: AppColors.accent,
            side: BorderSide(
              color: isSelected ? AppColors.accent : AppColors.border,
            ),
          );
        },
      ),
    );
  }
}
