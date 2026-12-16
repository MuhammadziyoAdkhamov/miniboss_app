import 'package:flutter/cupertino.dart';

import '../../theme/app_colors.dart';

/// Bo'lakli tanlagich: tanlangani yashil fonda, ✓ belgisi bilan.
class AppSegmented<T extends Object> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.groupValue,
    required this.children,
    required this.onValueChanged,
    this.padding = const EdgeInsets.all(3),
  });

  final T? groupValue;
  final Map<T, Widget> children;
  final ValueChanged<T?> onValueChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => CupertinoSlidingSegmentedControl<T>(
    groupValue: groupValue,
    thumbColor: kSelectedColor,
    padding: padding,
    onValueChanged: onValueChanged,
    children: {
      for (final e in children.entries)
        e.key: e.key != groupValue
            ? e.value
            : DefaultTextStyle.merge(
                style: const TextStyle(color: CupertinoColors.white),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.check_mark,
                      size: 16,
                      color: CupertinoColors.white,
                    ),
                    const SizedBox(width: 4),
                    Flexible(child: e.value),
                  ],
                ),
              ),
    },
  );
}
