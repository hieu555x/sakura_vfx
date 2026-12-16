# Graph Report - sakuga_vfx  (2026-12-17)

## Corpus Check
- 65 files · ~61,823 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 12 file(s) not represented in the graph (top: .ttf 4, (none) 3, .lock 1)

## Summary
- 1034 nodes · 1576 edges · 58 communities (46 shown, 12 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.84)
- Token cost: 3,600 input · 3,400 output

## Community Hubs (Navigation)
- FX Engine Core (SakugaFX)
- Controls Shared Chrome
- Custom Painters
- Katakana Data & Widgets
- Agent Status Control
- Interactive Demos (v1)
- Squashy Pointer Physics
- Windows Embedder Layer
- Command Palette Control
- Dropzone Control
- Katakana Painter & Chrome
- Theme Palette (Sk)
- Slider Control
- Progress Control
- Dial Control
- Pubspec & Dependencies
- Stepper Control
- Project Documentation
- SkControl Widget Base
- Button Control
- Swipe Deck Control
- Checkbox Animation
- Sortable List Control
- Plugin Registry
- Toggle Control
- Dialog Control
- Segmented Control
- Flutter View Controller
- Tooltip Control
- Popover Control
- Pull Refresh Control
- Select Control
- Composer Control
- Win32 Window Management
- Win32 Resources
- Tabs Control
- Toast Control
- Accordion Control
- Copy Control
- Web App Manifest
- Win32 Message Types
- Test Imports
- Input Control
- Window Class Registrar
- App Entry & Host
- FX Effect Types
- Analysis Options
- Point Geometry
- Size Geometry
- SakugaFX Notifier
- Said Callback Type
- Root Vsync
- App Icon Assets
- CMake Bundle Rules

## God Nodes (most connected - your core abstractions)
1. `Said` - 32 edges
2. `SkFrameDt` - 27 edges
3. `Win32Window` - 27 edges
4. `Spring` - 20 edges
5. `FlutterWindow` - 12 edges
6. `WindowClassRegistrar` - 8 edges
7. `Sakuga VFX — Flutter Clone` - 7 edges
8. `FlutterWindow::OnCreate()` - 6 edges
9. `_SkButtonDemoState` - 5 edges
10. `_SkCheckboxDemoState` - 5 edges

## Surprising Connections (you probably didn't know these)
- `Flutter Web Bootstrap Page (index.html)` --semantically_similar_to--> `Project-Level CMake Configuration`  [INFERRED] [semantically similar]
  web/index.html → windows/CMakeLists.txt
- `Sakuga VFX — Flutter Clone` --conceptually_related_to--> `Flutter Web Bootstrap Page (index.html)`  [INFERRED]
  README.md → web/index.html
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `FlutterWindow::OnCreate()` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.cpp → windows/flutter/generated_plugin_registrant.cc
- `FlutterWindow` --inherits--> `Win32Window`  [EXTRACTED]
  windows/runner/flutter_window.h → windows/runner/win32_window.h

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Flutter Windows Build Pipeline** — sakuga_vfx_windows_cmakelists_project_level_cmake_configuration, sakuga_vfx_windows_flutter_cmakelists_flutter_level_build_steps, sakuga_vfx_windows_flutter_cmakelists_flutter_interface_library, sakuga_vfx_windows_flutter_cmakelists_flutter_wrapper_app, sakuga_vfx_windows_flutter_cmakelists_flutter_assemble, sakuga_vfx_windows_runner_cmakelists_runner_project [EXTRACTED 1.00]
- **Katakana Rendering Pipeline** — sakuga_vfx_readme_potrace_vector_paths, sakuga_vfx_readme_38_brushed_katakana_words, sakuga_vfx_readme_svg_path_parser, sakuga_vfx_readme_gallery_page [EXTRACTED 1.00]
- **Sakuga Clone 'What's Inside' Composition** — sakuga_vfx_readme_gallery_page, sakuga_vfx_readme_31_anime_reactive_controls, sakuga_vfx_readme_sakugafx_layer, sakuga_vfx_readme_38_brushed_katakana_words [EXTRACTED 1.00]

## Communities (58 total, 12 thin omitted)

### Community 0 - "FX Engine Core (SakugaFX)"
Cohesion: 0.02
Nodes (75): accent, add, at, burst, clear, color, createTicker, cubes (+67 more)

### Community 1 - "Controls Shared Chrome"
Cohesion: 0.04
Nodes (45): CheckIcon, SkControl, _StatusIcon, _DeckCard, SakugaFXHost, agentPrompt, build, _buildGrid (+37 more)

### Community 2 - "Custom Painters"
Cohesion: 0.04
Nodes (42): _CheckPainter, _TickPainter, _ProgressPainter, build, createState, dispose, lit, paint (+34 more)

### Community 3 - "Katakana Data & Widgets"
Cohesion: 0.04
Nodes (36): _addHover, build, _clearAll, createState, _dismiss, dispose, _entries, _hoverToast (+28 more)

### Community 4 - "Agent Status Control"
Cohesion: 0.05
Nodes (37): build, createState, dispose, _Dot, _iconFor, kind, _pulse, _runHover (+29 more)

### Community 5 - "Interactive Demos (v1)"
Cohesion: 0.12
Nodes (37): _SkButtonDemoState, SkCheckboxDemo, _SkCheckboxDemoState, SkInputDemo, _SkInputDemoState, _SkProgressDemoState, _SkRadioDemoState, _SkRatingDemoState (+29 more)

### Community 6 - "Squashy Pointer Physics"
Cohesion: 0.05
Nodes (33): behavior, build, c, child, createState, didUpdateWidget, dispose, down (+25 more)

### Community 7 - "Windows Embedder Layer"
Cohesion: 0.07
Nodes (15): build, createState, dispose, _focused, _pick, _s, said, SkRadioDemo (+7 more)

### Community 8 - "Command Palette Control"
Cohesion: 0.06
Nodes (30): build, createState, dispose, _execRow, _execute, _open, _rows, _s (+22 more)

### Community 9 - "Dropzone Control"
Cohesion: 0.07
Nodes (26): build, color, _crash, createState, dash, dashInset, dashOpacity, dashRadius (+18 more)

### Community 10 - "Katakana Painter & Chrome"
Cohesion: 0.08
Nodes (23): active, box, build, bw, child, createState, display, fontSize (+15 more)

### Community 11 - "Theme Palette (Sk)"
Cohesion: 0.09
Nodes (22): acc, chip, dim, displayFamily, fill, fontFamily, ink, italicDisplay (+14 more)

### Community 12 - "Slider Control"
Cohesion: 0.09
Nodes (21): _bub, build, createState, dispose, _drag, _end, label, _lastGlobal (+13 more)

### Community 13 - "Progress Control"
Cohesion: 0.10
Nodes (19): build, _cloud, createState, dispose, initState, _nextSurge, paint, _pctTp (+11 more)

### Community 14 - "Dial Control"
Cohesion: 0.10
Nodes (20): _animating, _btnHover, build, createState, dispose, _overdrive, _overdriveHit, paint (+12 more)

### Community 15 - "Pubspec & Dependencies"
Cohesion: 0.10
Nodes (20): dependencies, flutter, description, dev_dependencies, flutter_lints, flutter_test, environment, sdk (+12 more)

### Community 16 - "Stepper Control"
Cohesion: 0.11
Nodes (18): _br, build, _Cap, _CapState, createState, disabled, dispose, _hit (+10 more)

### Community 18 - "Project Documentation"
Cohesion: 0.16
Nodes (20): 31 Anime-Reactive Controls (lib/controls/), 38 Brushed Katakana Words (lib/fx/katakana_data.dart), Gallery Page, Potrace Vector Paths, Reverse-Engineering Evidence Artifacts (rea_evidence/), Sakuga VFX — Flutter Clone, Sakuga VFX Gallery (finktheartist/sakuga-vfx), SakugaFX Layer (lib/fx/sakuga_fx.dart) (+12 more)

### Community 19 - "SkControl Widget Base"
Cohesion: 0.11
Nodes (14): build, child, color, cursor, decoration, onHover, onTap, padding (+6 more)

### Community 20 - "Button Control"
Cohesion: 0.11
Nodes (17): build, createState, dispose, _done, _invert, label, _m, _press (+9 more)

### Community 21 - "Swipe Deck Control"
Cohesion: 0.11
Nodes (17): build, _cards, createState, dispose, _drag, _dx, label, _lastSmear (+9 more)

### Community 22 - "Checkbox Animation"
Cohesion: 0.11
Nodes (15): _box, build, createState, _dash, dispose, _draw, initState, _on (+7 more)

### Community 23 - "Sortable List Control"
Cohesion: 0.12
Nodes (15): build, createState, dispose, _dragDy, _dragIndex, _gap, _items, _onDragEnd (+7 more)

### Community 24 - "Plugin Registry"
Cohesion: 0.15
Nodes (6): RegisterPlugins(), FlutterWindow::OnCreate(), FlutterWindow::OnDestroy(), FlutterWindow::FlutterWindow(), Win32Window::OnCreate(), Win32Window::OnDestroy()

### Community 25 - "Toggle Control"
Cohesion: 0.13
Nodes (14): build, createState, dispose, _flip, _k, knobX, _on, paint (+6 more)

### Community 26 - "Dialog Control"
Cohesion: 0.13
Nodes (14): build, _close, createState, dispose, _hoverTrig, _landed, _open, _openDialog (+6 more)

### Community 27 - "Segmented Control"
Cohesion: 0.13
Nodes (14): build, createState, dispose, _from, _ghostColors, _index, _opts, _pick (+6 more)

### Community 28 - "Flutter View Controller"
Cohesion: 0.14
Nodes (3): FlutterWindow, flutter_controller_, project_

### Community 29 - "Tooltip Control"
Cohesion: 0.14
Nodes (13): build, createState, dispose, _open, paint, _s, said, shouldRepaint (+5 more)

### Community 30 - "Popover Control"
Cohesion: 0.14
Nodes (13): _action, build, createState, dispose, _highlighted, _hoverItem, _open, _s (+5 more)

### Community 31 - "Pull Refresh Control"
Cohesion: 0.14
Nodes (13): build, _count, createState, dispose, _pull, _release, _s, said (+5 more)

### Community 32 - "Select Control"
Cohesion: 0.14
Nodes (13): build, createState, dispose, _hoverOpt, _open, _pick, _s, said (+5 more)

### Community 33 - "Composer Control"
Cohesion: 0.15
Nodes (10): build, _controller, createState, dispose, _focus, _lastPulse, _onChanged, _pulse (+2 more)

### Community 34 - "Win32 Window Management"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 35 - "Win32 Resources"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 37 - "Tabs Control"
Cohesion: 0.18
Nodes (10): build, createState, paint, _pick, said, _selected, shouldRepaint, SkTabsDemo (+2 more)

### Community 38 - "Toast Control"
Cohesion: 0.17
Nodes (10): build, createState, dispose, _hide, said, _show, _tick, _ticker (+2 more)

### Community 39 - "Accordion Control"
Cohesion: 0.17
Nodes (10): build, createState, dispose, _open, _s, said, _steps, _tick (+2 more)

### Community 40 - "Copy Control"
Cohesion: 0.20
Nodes (8): build, _copy, createState, _invert, said, SkCopyDemo, _SkCopyDemoState, _value

### Community 41 - "Web App Manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 44 - "Input Control"
Cohesion: 0.25
Nodes (6): build, _controller, createState, dispose, _onFocus, said

### Community 45 - "Window Class Registrar"
Cohesion: 0.25
Nodes (3): WindowClassRegistrar, class_registered_, instance_

### Community 47 - "FX Effect Types"
Cohesion: 0.40
Nodes (5): FxEffect, _FxParticle, FxRibbon, FxSmear, FxWord

### Community 48 - "Analysis Options"
Cohesion: 0.50
Nodes (3): analyzer, exclude, include

### Community 49 - "Point Geometry"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 50 - "Size Geometry"
Cohesion: 0.50
Nodes (3): Size, height, width

## Knowledge Gaps
- **641 isolated node(s):** `child`, `onTap`, `onHover`, `padding`, `decoration` (+636 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 767 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32 Window Management` to `Win32 Resources`, `Windows Embedder Layer`, `Win32 Message Types`, `Point Geometry`, `Size Geometry`, `Plugin Registry`, `Flutter View Controller`?**
  _High betweenness centrality (0.053) - this node is a cross-community bridge._
- **What connects `child`, `onTap`, `onHover` to the rest of the system?**
  _641 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `FX Engine Core (SakugaFX)` be split into smaller, more focused modules?**
  _Cohesion score 0.024691358024691357 - nodes in this community are weakly interconnected._
- **Why does `Said` connect `Said Callback Type` to `Custom Painters`, `Katakana Data & Widgets`, `Agent Status Control`, `Windows Embedder Layer`, `Command Palette Control`, `Dropzone Control`, `Slider Control`, `Progress Control`, `Dial Control`, `Stepper Control`, `SkControl Widget Base`, `Button Control`, `Swipe Deck Control`, `Checkbox Animation`, `Sortable List Control`, `Toggle Control`, `Dialog Control`, `Segmented Control`, `Tooltip Control`, `Popover Control`, `Pull Refresh Control`, `Select Control`, `Composer Control`, `Tabs Control`, `Toast Control`, `Accordion Control`, `Copy Control`, `Input Control`?**
  _High betweenness centrality (0.048) - this node is a cross-community bridge._
- **Should `Controls Shared Chrome` be split into smaller, more focused modules?**
  _Cohesion score 0.04421768707482993 - nodes in this community are weakly interconnected._
- **Why does `Spring` connect `Pull Refresh Control` to `Select Control`, `FX Engine Core (SakugaFX)`, `Agent Status Control`, `Toast Control`, `Windows Embedder Layer`, `Accordion Control`, `Command Palette Control`, `Squashy Pointer Physics`, `Slider Control`, `Stepper Control`, `Swipe Deck Control`, `Checkbox Animation`, `Sortable List Control`, `Toggle Control`, `Dialog Control`, `Segmented Control`, `Tooltip Control`, `Popover Control`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Should `Custom Painters` be split into smaller, more focused modules?**
  _Cohesion score 0.043478260869565216 - nodes in this community are weakly interconnected._