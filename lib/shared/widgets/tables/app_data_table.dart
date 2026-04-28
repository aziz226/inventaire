import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Simple, styled wrapper around Material [DataTable] with horizontal scroll
/// fallback on narrow viewports.
class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 120,
  });

  final List<String> columns;
  final List<List<Widget>> rows;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final required = columns.length * minColumnWidth;
        final needsScroll = required > constraints.maxWidth;

        final table = DataTable(
          headingRowColor: WidgetStatePropertyAll(AppColors.background),
          headingRowHeight: 44,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 64,
          horizontalMargin: AppSpacing.s16,
          columnSpacing: AppSpacing.s24,
          dividerThickness: 0.5,
          headingTextStyle: AppTextStyles.label.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
          dataTextStyle: AppTextStyles.body,
          columns: [
            for (final c in columns) DataColumn(label: Text(c)),
          ],
          rows: [
            for (final row in rows)
              DataRow(
                cells: [for (final cell in row) DataCell(cell)],
              ),
          ],
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.r8),
          child: needsScroll
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: required),
                    child: table,
                  ),
                )
              : table,
        );
      },
    );
  }
}
