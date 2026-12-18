# Sakuga Controls Parameterization — Batch 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Re-establish the package/example split, then extract the first three real widgets (`SkButton`, `SkToggle`, `SkSlider`) from their gallery demos.

**Architecture:** Real widgets own visuals + squash animation + FX choreography and live flat in `lib/controls/`; gallery demos become thin wrappers in `example/lib/demos/` that only narrate via semantic callbacks. `SakugaFX.instance` + `SakugaFXHost` stay unchanged; `fx: false` suppresses every `SakugaFX` call but keeps in-widget animation.

**Tech Stack:** Flutter SDK only (no new packages), Dart ^3.13.5, `flutter_lints` ^6.0.0, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-19-sk-controls-parameterization-design.md`

## Global Constraints

- Dependencies: Flutter SDK only — no new packages.
- `environment: sdk: ^3.13.5`; `flutter_lints: ^6.0.0`.
- `SakugaFX.instance` singleton + `SakugaFXHost` overlay mechanism unchanged.
- Fonts Nunito/Inter stay declared in the package `pubspec.yaml`.
- Every real widget gets `bool fx = true`; `false` = no `SakugaFX` calls at all, squash/press animation still runs.
- Real widgets never import or expose `Said`.
- Gallery visuals, narration text and behavior stay pixel-identical.
- Tests: finite `pump` only — never `pumpAndSettle` (tickers run continuously).
- Batch gate: `flutter analyze` + `flutter test` green in package AND example, then commit. Tasks within a batch commit individually (safer than the approved minimum of one commit per batch).

---

### Task 1: Re-establish package + example split

The working tree was reset to `init`; this task re-applies the previously validated structure, plus the `shared.dart` split from the spec.

**Files:**
- Create: `example/pubspec.yaml`, `example/analysis_options.yaml`, `example/README.md`, `example/.gitignore`, `example/lib/demos/shared.dart`, `example/lib/demos/demos.dart`, `example/test/gallery_smoke_test.dart`, `test/katakana_test.dart`, `lib/sakuga_vfx.dart`
- Move: `lib/main.dart` → `example/lib/main.dart`; `lib/gallery_page.dart` → `example/lib/gallery_page.dart`; 30 demo files `lib/controls/v1/*.dart` + `lib/controls/v2/*.dart` → `example/lib/demos/`
- Delete: `lib/controls/v1.dart`, `lib/controls/v2.dart`, `test/smoke_test.dart`, `example/test/widget_test.dart` (flutter create default)
- Modify: `lib/controls/shared.dart` (split), root `pubspec.yaml` (description), `analysis_options.yaml` (exclude example), `README.md` (package section)

**Interfaces:**
- Produces: package barrel `lib/sakuga_vfx.dart` exporting `controls/shared.dart` (`SkControl`, `CheckIcon`), `fx/*`, `theme.dart`, `widgets/chrome.dart`; demo-side `example/lib/demos/shared.dart` exporting `Said` + `starPath` + re-exporting the package shared file.

- [ ] **Step 1: Move app + demo files, delete old barrels**

```bash
# 30 demo files move flat into example/lib/demos/
# v1 (11): button checkbox input progress radio rating slider tabs toast toggle tooltip
# v2 (19): accordion agent_status command composer copy dial dialog dropzone
#          hold_button notify_stack otp popover pull_refresh segmented select
#          sortable star_rating stepper swipe_deck
```

- [ ] **Step 2: Rewrite demo imports (scripted, deterministic)**

Mapping applied to every moved file:
- `'../../fx/sakuga_fx.dart'` → `'package:sakuga_vfx/fx/sakuga_fx.dart'`
- `'../../fx/squashy.dart'` → `'package:sakuga_vfx/fx/squashy.dart'`
- `'../../theme.dart'` → `'package:sakuga_vfx/theme.dart'`
- `'../../widgets/chrome.dart'` → `'package:sakuga_vfx/widgets/chrome.dart'`
- `'../shared.dart'` → `'shared.dart'`

Before running, verify no unmapped relative imports exist:

Run: `grep -rhoE "import '\.[^']+'" lib/controls/v1 lib/controls/v2 | sort -u`
Expected: exactly the five strings above.

- [ ] **Step 3: Split `shared.dart`**

`lib/controls/shared.dart` keeps only `SkControl`, `CheckIcon`, `_CheckPainter` (drop `import 'dart:math'`, `typedef Said`, `starPath`). New `example/lib/demos/shared.dart`:

```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

export 'package:sakuga_vfx/controls/shared.dart';

typedef Said = ValueChanged<String>;

/// A five-point star shape (demo painters only).
Path starPath(double r) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final rad = i.isEven ? r : r * 0.45;
    final pt = Offset(math.cos(a) * rad, math.sin(a) * rad);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  return path;
}
```

- [ ] **Step 4: Example scaffolding + barrels + test split**

`example/pubspec.yaml`: name `sakuga_vfx_example`, path dep `../`, `uses-material-design: true` (no fonts — package bundles them). `example/lib/demos/demos.dart`: export all 30 demo files + `shared.dart`. `lib/sakuga_vfx.dart`: export `controls/shared.dart`, `fx/katakana.dart`, `fx/katakana_data.dart`, `fx/sakuga_fx.dart`, `fx/squashy.dart`, `theme.dart`, `widgets/chrome.dart`. `example/lib/main.dart` + `example/lib/gallery_page.dart` import `package:sakuga_vfx/sakuga_vfx.dart` + local files. Root `test/katakana_test.dart` keeps the katakana test; `example/test/gallery_smoke_test.dart` keeps the gallery widget test (imports `package:sakuga_vfx/sakuga_vfx.dart` + `package:sakuga_vfx_example/gallery_page.dart`).

- [ ] **Step 5: Root config re-applies** — pubspec description (package-oriented), `analysis_options.yaml` gains `- example/**`, README gains "Use as a package" section.

- [ ] **Step 6: Platform folders + default-test cleanup**

Run in `example/`: `flutter create --platforms=web,windows --project-name sakuga_vfx_example .` then delete the generated `example/test/widget_test.dart` (references non-existent `MyApp`).

- [ ] **Step 7: Batch gates** — `flutter pub get` (root; resolves example), `flutter analyze` (root), `flutter test` (root), `flutter analyze` (example), `flutter test` (example). All green.

- [ ] **Step 8: Commit** — `Restore package and example split` (body: notes the reset loss).

### Task 2: Extract `SkButton`

**Files:**
- Create: `lib/controls/button.dart`
- Modify: `example/lib/demos/button.dart` (thin wrapper), `lib/sakuga_vfx.dart` (+1 export)
- Test: `test/controls/sk_button_test.dart`

**Interfaces:**
- Produces: `class SkButton extends StatefulWidget` with `const SkButton({super.key, required String label, bool secondary = false, VoidCallback? onPressed, bool fx = true})` — fires `onPressed` on pointer release; `fx: false` gates every `SakugaFX` call (`burst`, `sfx('don')`, `ring`, `glints`, `sfx('kira')`, secondary `ticks`); impact-frame inversion, tilt, squash and the primary check-landing stay in-widget.

- [ ] **Step 1: Failing test** (`fx: false`, `MaterialApp` + `Scaffold`; tap → pump 900 ms to expire the 90 ms / 760 ms delayed futures):

```dart
testWidgets('SkButton fires onPressed on release', (tester) async {
  var pressed = 0;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(
        child: SkButton(label: 'SAVE', fx: false, onPressed: () => pressed++),
      ),
    ),
  ));
  await tester.tap(find.byType(SkButton));
  await tester.pump(const Duration(milliseconds: 900));
  expect(pressed, 1);
});

testWidgets('fx off leaves the SakugaFX overlay untouched', (tester) async {
  SakugaFX.instance.effects.clear();
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Center(child: SkButton(label: 'SAVE', fx: false))),
  ));
  await tester.tap(find.byType(SkButton));
  await tester.pump(const Duration(milliseconds: 900));
  expect(SakugaFX.instance.effects, isEmpty);
});
```

- [ ] **Step 2: Run** `flutter test test/controls/sk_button_test.dart` — expected FAIL (`button.dart` not found).
- [ ] **Step 3: Implement** — port the demo body verbatim into `SkButton`, replacing `widget.said('Clicked')` with `widget.onPressed?.call()` (both secondary and primary branches) and wrapping every `fx.*` call in `if (widget.fx)`. Label is required; no demo defaults.
- [ ] **Step 4: Thin demo** — `SkButtonDemo({secondary, required said, label})` → `SkButton(label: label ?? (secondary ? 'Cancel' : 'Confirm'), secondary: secondary, onPressed: () => said('Clicked'))`; stateless.
- [ ] **Step 5: Gates** — analyze + test green (package + example); gallery buttons render identically.
- [ ] **Step 6: Commit** — `Extract SkButton from gallery demo`

### Task 3: Extract `SkToggle`

**Files:** Create `lib/controls/toggle.dart`; Modify `example/lib/demos/toggle.dart`, `lib/sakuga_vfx.dart`; Test `test/controls/sk_toggle_test.dart`.

**Interfaces:**
- Produces: `class SkToggle extends StatefulWidget` with `const SkToggle({super.key, required bool value, ValueChanged<bool>? onChanged, bool fx = true})` — strictly controlled: tap reports `onChanged(!value)`; the knob spring tracks `value` in `didUpdateWidget`; `fx: false` gates `ticks` + `sfx('pon')`.

- [ ] **Step 1: Failing test**

```dart
testWidgets('SkToggle reports the next value', (tester) async {
  bool? next;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(
        child: SkToggle(value: false, fx: false, onChanged: (v) => next = v),
      ),
    ),
  ));
  await tester.tap(find.byType(SkToggle));
  await tester.pump(const Duration(milliseconds: 100));
  expect(next, isTrue);
});
```

- [ ] **Step 2: Run** — expected FAIL.
- [ ] **Step 3: Implement** — port painter + layout verbatim; internal state = `_k` spring + `_stretch` + ticker only; `didUpdateWidget` sets `_k.to = value ? 1 : 0` and kicks the ticker; tap handler = `onChanged?.call(!widget.value)` + fx (gated) using `!widget.value` as the new side.
- [ ] **Step 4: Thin demo** — stateful wrapper holding `_on`, narrating `'change: ${v ? 'on' : 'off'}'`.
- [ ] **Step 5: Gates** green.
- [ ] **Step 6: Commit** — `Extract SkToggle from gallery demo`

### Task 4: Extract `SkSlider`

**Files:** Create `lib/controls/slider.dart`; Modify `example/lib/demos/slider.dart`, `lib/sakuga_vfx.dart`; Test `test/controls/sk_slider_test.dart`.

**Interfaces:**
- Produces: `class SkSlider extends StatefulWidget` with `const SkSlider({super.key, required double value, ValueChanged<double>? onChanged, ValueChanged<double>? onChangeEnd, bool fx = true})` — drag/tap reports clamped value via `onChanged`; `onChangeEnd` fires on drag end (Material Slider convention); `fx: false` gates `smear` + `ticks`.

- [ ] **Step 1: Failing test**

```dart
testWidgets('SkSlider reports drag values', (tester) async {
  double? last;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Center(
        child: SkSlider(value: 0.3, fx: false, onChanged: (v) => last = v),
      ),
    ),
  ));
  await tester.drag(find.byType(SkSlider), const Offset(80, 0));
  await tester.pump(const Duration(milliseconds: 100));
  expect(last, isNotNull);
  expect(last!, greaterThan(0.3));
});
```

- [ ] **Step 2: Run** — expected FAIL.
- [ ] **Step 3: Implement** — painter + bubble TextPainter cache verbatim; internal state = `_bub` spring, `_thumbSquash`, `_lastGlobal`, `_dragStartValue` (set on `onTapDown`/`onHorizontalDragStart`); thumb position reads `widget.value`; `_end` compares `widget.value` to `_dragStartValue` for the ticks FX, then fires `onChangeEnd`.
- [ ] **Step 4: Thin demo** — wrapper narrating `'input: NN'` via `onChanged` and `'change: NN'` via `onChangeEnd`.
- [ ] **Step 5: Gates** green.
- [ ] **Step 6: Commit** — `Extract SkSlider from gallery demo`

---

## Batches 2–5 roadmap (detailed plan written at each batch start)

Each control follows the Task 2–4 recipe: failing test (fx: false) → extract verbatim with `fx` gating + semantic callbacks → thin narrating demo → gates → commit.

- **Batch 2 (v1, 8):** `SkCheckbox(value, onChanged)`, `SkInput({controller, onChanged, onSubmitted, hintText})`, `SkProgress(value)`, `SkRadio<T>(value, groupValue, onChanged)`, `SkRating(value, onChanged)`, `SkTabs(tabs, index, onChanged)`, `SkToast.show(context, message)` static helper, `SkTooltip(message, child)`.
- **Batch 3 (v2 simple, 7):** `SkCopy(value)`, `SkSegmented(options, index, onChanged)`, `SkStepper(value, onChanged, min, max)`, `SkOtp(length, onCompleted)`, `SkAccordion(steps)`, `SkDial(value, onChanged)`, `SkStarRating` (dedup vs `SkRating` decided at batch start).
- **Batch 4 (v2 medium, 7):** `SkAgentStatus(state)`, `SkPullRefresh(onRefresh)`, `SkNotifyStack(items)`, `SkPopover(items, onSelected)`, `SkSelect(options, value, onChanged)`, `SkComposer(controller, onSubmitted)`, `SkHoldButton(duration, onCompleted)`.
- **Batch 5 (v2 complex, 5):** `SkCommand(actions, onExecute)`, `SkDialog` (controller-opened), `SkSwipeDeck(cards, onSwipe)`, `SkSortable(items, onReorder)`, `SkDropzone(onDropped)`.
- **Final task:** reconcile 30 exported files vs 31 gallery cards; README + version bump; full suite across package + example; platform smoke run.

All widgets carry `bool fx = true` unless the control has no SakugaFX choreography.
