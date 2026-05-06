import 'package:flutter/material.dart';

// Implements PreferredSizeWidget so Flutter accepts this in the appBar slot of a Scaffold.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;

  static const double _height = 75;
  static const double _topPadding = 20;

  const CustomAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: _height,
      title: Padding(
        padding: const EdgeInsets.only(top: _topPadding),
        child: title,
      ),
      actions: actions,
    );
  }

  // Flutter reads this to size the AppBar slot before laying out the Scaffold.
  @override
  Size get preferredSize => const Size.fromHeight(_height);
}
