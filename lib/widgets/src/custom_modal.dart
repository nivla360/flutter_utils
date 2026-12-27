import 'package:flutter/material.dart';
import 'package:flutter_utils/extensions/extensions.dart';
import './close_button_rounded.dart';


class CustomModal extends StatelessWidget {
  final String? title;
  final Widget? bottomButton;
  final EdgeInsetsGeometry padding;
  final List<Widget> actions;
  final double? height;

  /// As high as what is in it, for a few words or a question, and at most as
  /// high as the others. What is longer scrolls, and [bottomButton] stays.
  final bool fitsContent;
  final Widget child;

  const CustomModal(
      {required this.child,
        this.title,
        this.actions = const [],
        this.height,
        this.padding = const EdgeInsets.all(15),
        this.bottomButton,
        this.fitsContent = false,
        Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    const borderRadius = Radius.circular(15);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topRight: borderRadius, topLeft: borderRadius),
      child: fitsContent ? _fitted(context) : Container(
        color: context.theme.scaffoldBackgroundColor,
        height: height ?? (context.height * .85),
        padding: padding,
        child: (title == null && bottomButton == null)
            ? child
            : Column(
          children: [
            _header(context),
            Expanded(child: child),
            if (bottomButton != null)
              bottomButton!.paddingOnly(top: 10)
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title ?? '',
              style: context.theme.appBarTheme.titleTextStyle,
            ),
          ),
          ...actions,
          const CloseButtonRounded().paddingOnly(left: 3),
        ],
      ).paddingOnly(bottom: 10);

  Widget _fitted(BuildContext context) => Container(
        color: context.theme.scaffoldBackgroundColor,
        constraints: BoxConstraints(maxHeight: height ?? context.height * .85),
        padding: padding,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null || bottomButton != null)
                        _header(context),
                      child,
                    ],
                  ),
                ),
              ),
              if (bottomButton != null) bottomButton!.paddingOnly(top: 15),
            ],
          ),
        ),
      );
}
