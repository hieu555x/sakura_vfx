/// Sakuga VFX — anime-reactive Flutter controls with spring squash-and-stretch,
/// a global drawn-effects overlay (SakugaFX) and 38 brushed katakana SFX
/// words. Port of the Sakuga VFX gallery (finktheartist/sakuga-vfx).
///
/// Wrap your app once so effects have a canvas to draw on:
///
/// ```dart
/// import 'package:sakuga_vfx/sakuga_vfx.dart';
///
/// SakugaFXHost(child: MyApp());
/// ```
library;

export 'controls/button.dart';
export 'controls/shared.dart';
export 'controls/slider.dart';
export 'controls/toggle.dart';
export 'fx/katakana.dart';
export 'fx/katakana_data.dart';
export 'fx/sakuga_fx.dart';
export 'fx/squashy.dart';
export 'theme.dart';
export 'widgets/chrome.dart';
