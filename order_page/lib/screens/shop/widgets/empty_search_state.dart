import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';

/// Clean empty state when search / category / quick filters return no matches.
class EmptySearchState extends StatelessWidget {
  const EmptySearchState({
    super.key,
    required this.query,
    required this.onReset,
  });

  final String query;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.search_off_rounded,
            size: 28,
            color: AppColors.mutedText,
          ),
          const SizedBox(height: 10),
          Text(
            query.isNotEmpty
                ? 'No matches for "$query"'
                : 'Nothing matches these filters',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Try clearing filters or searching across Nescafé, Safal, and Main Canteen.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.burgundy,
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: onReset,
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }
}
