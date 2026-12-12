import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/widget/dpad_focus.dart';

class CustomListTile extends StatelessWidget {
  final Widget? icon;
  final Widget title;
  final Widget subTitle;
  final Widget? trailing;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const CustomListTile({
    this.icon,
    required this.title,
    required this.subTitle,
    this.trailing,
    this.padding = const EdgeInsets.all(15),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DpadFocusable(
      borderRadius: BorderRadius.circular(12),
      backgroundColor: Theme.of(context).colorScheme.secondaryContainerIfDark,
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 15),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: title,
                  ),
                  const SizedBox(height: 5),
                  subTitle,
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
