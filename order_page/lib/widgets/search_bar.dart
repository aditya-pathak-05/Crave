import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Clean, flat search well matching natural mobile ordering apps.
class CraveSearchBar extends StatefulWidget {
  const CraveSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.isSearchingAllOutlets = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool isSearchingAllOutlets;

  @override
  State<CraveSearchBar> createState() => _CraveSearchBarState();
}

class _CraveSearchBarState extends State<CraveSearchBar> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
    widget.controller.addListener(_onText);
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    widget.controller.removeListener(_onText);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.trim().isNotEmpty;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focused ? AppColors.mutedTaupe : Colors.transparent,
          width: 1.1,
        ),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(width: 12),
          Icon(
            Icons.search_rounded,
            size: 20,
            color: _focused ? AppColors.burgundy : AppColors.mutedText,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              style: textTheme.bodyLarge?.copyWith(fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search all 3 outlets — coffee, maggi, samosa...',
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedText,
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: hasText
                ? Row(
                    key: const ValueKey<String>('clear'),
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (widget.isSearchingAllOutlets)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.burgundyTint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'All 3 outlets',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.burgundy,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          widget.onClear();
                          _focusNode.requestFocus();
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.earthBrown,
                        ),
                      ),
                    ],
                  )
                : const SizedBox(key: ValueKey<String>('idle'), width: 12),
          ),
        ],
      ),
    );
  }
}
