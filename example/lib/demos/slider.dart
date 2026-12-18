import 'package:flutter/material.dart';
import 'package:sakuga_vfx/controls/slider.dart';

import 'shared.dart';

/// `<sakuga-slider>` gallery demo — narrates drags and drag ends.
class SkSliderDemo extends StatefulWidget {
  const SkSliderDemo({super.key, required this.said});

  final Said said;

  @override
  State<SkSliderDemo> createState() => _SkSliderDemoState();
}

class _SkSliderDemoState extends State<SkSliderDemo> {
  double _v = 0.30;

  @override
  Widget build(BuildContext context) {
    return SkSlider(
      value: _v,
      onChanged: (v) {
        setState(() => _v = v);
        widget.said('input: ${(v * 100).round()}');
      },
      onChangeEnd: (v) => widget.said('change: ${(v * 100).round()}'),
    );
  }
}
