import 'package:flutter/material.dart';
import 'package:sakuga_vfx/controls/button.dart';

import 'shared.dart';

/// `<sakuga-button>` gallery demo — narrates the click.
class SkButtonDemo extends StatelessWidget {
  const SkButtonDemo({
    super.key,
    this.secondary = false,
    required this.said,
    this.label,
  });

  final bool secondary;
  final Said said;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return SkButton(
      label: label ?? (secondary ? 'Cancel' : 'Confirm'),
      secondary: secondary,
      onPressed: () => said('Clicked'),
    );
  }
}
