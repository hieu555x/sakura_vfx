import 'package:flutter/material.dart';
import 'package:sakuga_vfx/controls/toggle.dart';

import 'shared.dart';

/// `<sakuga-toggle>` gallery demo — narrates the flip.
class SkToggleDemo extends StatefulWidget {
  const SkToggleDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkToggleDemo> createState() => _SkToggleDemoState();
}

class _SkToggleDemoState extends State<SkToggleDemo> {
  bool _on = false;

  @override
  Widget build(BuildContext context) {
    return SkToggle(
      value: _on,
      onChanged: (v) {
        setState(() => _on = v);
        widget.said('change: ${v ? 'on' : 'off'}');
      },
    );
  }
}
