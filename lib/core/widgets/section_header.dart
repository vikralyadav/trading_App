import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// A quiet, uppercase column-header strip for dense tables.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: DefaultTextStyle(
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textFaint,
          letterSpacing: 0.8,
        ),
        child: Row(children: children),
      ),
    );
  }
}
