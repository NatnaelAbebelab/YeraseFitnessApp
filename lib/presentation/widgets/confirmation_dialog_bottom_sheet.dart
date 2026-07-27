import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart';

class BottomSheetAction {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  BottomSheetAction({
    required this.text,
    required this.onPressed,
    this.isPrimary = false,
  });
}

class ReusableConfirmationBottomSheet extends StatelessWidget {
  final IconData? iconData;
  final Color? iconColor;
  final double iconSize;
  final String title;
  final Color? titleColor;
  final String? description;
  final Color? descriptionColor;
  final Widget? descriptionWidget;
  final List<BottomSheetAction> actions;
  final Color backgroundColor;

  const ReusableConfirmationBottomSheet({
    super.key,
    this.iconData,
    this.iconColor,
    this.iconSize = 50.0,
    required this.title,
    this.titleColor,
    this.description,
    this.descriptionColor,
    this.descriptionWidget,
    required this.actions,
    this.backgroundColor = ColorName.darkColor,
  }) : assert(actions.length == 1 || actions.length == 2,
            'Must provide 1 or 2 actions.');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final effectiveBackgroundColor = backgroundColor;
    final effectiveTitleColor = titleColor ?? ColorName.primaryColor;
    final effectiveDescriptionColor =
        descriptionColor ?? Colors.white.withValues(alpha: 0.85);
    final effectiveIconColor = iconColor ?? ColorName.primaryColor;

    final primaryButtonTextColor = ColorName.darkColor;
    final secondaryButtonTextColor = Colors.white70;
    final primaryButtonBackgroundColor = ColorName.primaryColor;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom + 10
            : 20,
      ),
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          if (iconData != null) ...[
            Icon(
              iconData,
              color: effectiveIconColor,
              size: iconSize,
            ),
            const SizedBox(height: 16),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: effectiveTitleColor,
            ),
          ),
          const SizedBox(height: 12),
          if (description != null && description!.isNotEmpty) ...[
            Text(
              description!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: effectiveDescriptionColor,
                height: 1.5,
              ),
            ),
            SizedBox(height: descriptionWidget != null ? 16 : 28),
          ],
          if (descriptionWidget != null) ...[
            descriptionWidget!,
            const SizedBox(height: 28),
          ],
          if (description == null || description!.isEmpty)
            const SizedBox(height: 20),
          _buildActionButtons(
            context,
            actions,
            primaryButtonBackgroundColor,
            primaryButtonTextColor,
            secondaryButtonTextColor,
          ),
          const SizedBox(height: 10.0),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    List<BottomSheetAction> actions,
    Color primaryButtonBgColor,
    Color primaryButtonFgColor,
    Color secondaryButtonFgColor,
  ) {
    if (actions.length == 1) {
      final action = actions.first;
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: action.isPrimary ? primaryButtonBgColor : null,
          foregroundColor:
              action.isPrimary ? primaryButtonFgColor : secondaryButtonFgColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          elevation: action.isPrimary ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          side: !action.isPrimary
              ? BorderSide(color: secondaryButtonFgColor.withValues(alpha: 0.5))
              : null,
        ),
        onPressed: () {
          Navigator.of(context).pop();
          action.onPressed();
        },
        child: Text(action.text,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    } else {
      BottomSheetAction firstAction = actions[0];
      BottomSheetAction secondAction = actions[1];
      if (firstAction.isPrimary && !secondAction.isPrimary) {
      } else if (!firstAction.isPrimary && secondAction.isPrimary) {
      } else {
        firstAction = actions[0];
        secondAction = actions[1];
      }
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(
                    color: secondaryButtonFgColor.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                foregroundColor: secondaryButtonFgColor,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                firstAction.onPressed();
              },
              child: Text(firstAction.text,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryButtonBgColor,
                foregroundColor: primaryButtonFgColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                secondAction.onPressed();
              },
              child: Text(secondAction.text,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      );
    }
  }
}

Future<void> showReusableConfirmationBottomSheet({
  required BuildContext context,
  IconData? iconData,
  Color? iconColor,
  double iconSize = 50.0,
  required String title,
  Color? titleColor,
  String? description,
  Color? descriptionColor,
  required List<BottomSheetAction> actions,
  Color backgroundColor = ColorName.darkColor,
  Widget? descriptionWidget,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (BuildContext dialogContext) {
      return ReusableConfirmationBottomSheet(
        iconData: iconData,
        iconColor: iconColor,
        iconSize: iconSize,
        title: title,
        titleColor: titleColor,
        description: description,
        descriptionColor: descriptionColor,
        actions: actions,
        backgroundColor: backgroundColor,
        descriptionWidget: descriptionWidget,
      );
    },
  );
}
