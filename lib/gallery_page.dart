import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controls/v1.dart';
import 'controls/v2.dart';
import 'fx/sakuga_fx.dart';
import 'theme.dart';
import 'widgets/chrome.dart';

const _repo = 'finktheartist/sakuga-vfx';
const _siteBase = 'https://sakuga-vfx.vercel.app';

class _Item {
  const _Item({
    required this.id,
    required this.name,
    required this.tag,
    required this.how,
    required this.builder,
    this.tall = false,
    this.top = false,
    this.wide = false,
  });

  final String id;
  final String name;
  final String tag;
  final String how;
  final Widget Function(ValueChanged<String> said) builder;
  final bool tall;
  final bool top;
  final bool wide;
}

final _v2Items = <_Item>[
  _Item(
    id: 'dropzone',
    name: 'Crater Dropzone',
    tag: 'sakuga-dropzone',
    tall: true,
    how: 'Drag the sample chip (or drop any real file) onto the box.',
    builder: (said) => SkDropzoneDemo(said: said),
  ),
  _Item(
    id: 'command',
    name: 'Command Palette',
    tag: 'sakuga-command',
    tall: true,
    how: 'Click Open ⌘K (or press ⌘K), pick a row, and execute.',
    builder: (said) => SkCommandDemo(said: said),
  ),
  _Item(
    id: 'agent-status',
    name: 'AI Agent Status',
    tag: 'sakuga-agent-status',
    how: 'Tap any state or hit Run turn ▶.',
    builder: (said) => SkAgentStatusDemo(said: said),
  ),
  _Item(
    id: 'select',
    name: 'Katana Select',
    tag: 'sakuga-select',
    tall: true,
    top: true,
    how: 'Click to slice the seam open, then pick an option.',
    builder: (said) => SkSelectDemo(said: said),
  ),
  _Item(
    id: 'pull-refresh',
    name: 'Liquid Pull-to-Refresh',
    tag: 'sakuga-pull-refresh',
    tall: true,
    top: true,
    how: 'Drag the Feed card downward and release.',
    builder: (said) => SkPullRefreshDemo(said: said),
  ),
  _Item(
    id: 'swipe-deck',
    name: 'Wind-Smear Swipe Deck',
    tag: 'sakuga-swipe-deck',
    how: 'Drag or flick cards left or right.',
    builder: (said) => SkSwipeDeckDemo(said: said),
  ),
  _Item(
    id: 'stepper',
    name: 'Kinetic Stepper',
    tag: 'sakuga-stepper',
    how: 'Tap − or + (or use Arrow keys) to roll digits.',
    builder: (said) => SkStepperDemo(said: said),
  ),
  _Item(
    id: 'copy',
    name: 'Impact Copy Pill',
    tag: 'sakuga-copy',
    how: 'Click to snap a 2-frame impact flash and copy.',
    builder: (said) => SkCopyDemo(said: said),
  ),
  _Item(
    id: 'accordion',
    name: 'Cape-Whip Accordion',
    tag: 'sakuga-accordion',
    tall: true,
    top: true,
    how: 'Click to crack open with curling wind ribbons.',
    builder: (said) => SkAccordionDemo(said: said),
  ),
  _Item(
    id: 'segmented',
    name: 'Flash-Step Segmented Bar',
    tag: 'sakuga-segmented',
    how: 'Click any tab to Shunpo dash and skid-brake.',
    builder: (said) => SkSegmentedDemo(said: said),
  ),
  _Item(
    id: 'composer',
    name: 'Beam-Launch Composer',
    tag: 'sakuga-composer',
    tall: true,
    how: 'Type for key pulses, then hit Enter or ↑ to rocket launch.',
    builder: (said) => SkComposerDemo(said: said),
  ),
  _Item(
    id: 'otp',
    name: 'Combo-Chain OTP',
    tag: 'sakuga-otp',
    how: 'Type 4 digits or hit Simulate combo for a 4-hit finisher.',
    builder: (said) => SkOtpDemo(said: said),
  ),
  _Item(
    id: 'dialog',
    name: 'Ground-Slam Dialog',
    tag: 'sakuga-dialog',
    tall: true,
    how: 'Click Open Dialog for a sky-drop crater slam & blade zip-up.',
    builder: (said) => SkDialogDemo(said: said),
  ),
  _Item(
    id: 'hold-button',
    name: 'Power-Charge Hold',
    tag: 'sakuga-hold-button',
    how: 'Press & hold (or simulate) until the button shatters.',
    builder: (said) => SkHoldButtonDemo(said: said),
  ),
  _Item(
    id: 'star-rating',
    name: 'Combo-Slash Star Rating',
    tag: 'sakuga-star-rating',
    how: 'Hover to wind-charge, then click 5 for Z-slash + cross-nova.',
    builder: (said) => SkStarRatingDemo(said: said),
  ),
  _Item(
    id: 'notify-stack',
    name: 'Itano Notification Stack',
    tag: 'sakuga-notify-stack',
    tall: true,
    how: 'Click + Incoming, dismiss a toast, or hit Clear all.',
    builder: (said) => SkNotifyStackDemo(said: said),
  ),
  _Item(
    id: 'popover',
    name: 'Ninja-Scroll Popover',
    tag: 'sakuga-popover',
    tall: true,
    top: true,
    how: 'Click Actions ▾ to unfurl and roll back into a smoke ring.',
    builder: (said) => SkPopoverDemo(said: said),
  ),
  _Item(
    id: 'sortable',
    name: 'Mecha-Lock Sortable List',
    tag: 'sakuga-sortable',
    tall: true,
    how: 'Grab & drag any row to sort (or use Arrow keys / Demo swap).',
    builder: (said) => SkSortableDemo(said: said),
  ),
  _Item(
    id: 'dial',
    name: 'Overdrive Tachometer Dial',
    tag: 'sakuga-dial',
    tall: true,
    how: 'Drag the dial up toward 2.0 MAX or hit Overdrive ▶.',
    builder: (said) => SkDialDemo(said: said),
  ),
];

final _v1Items = <_Item>[
  _Item(
    id: 'button',
    name: 'Primary button',
    tag: 'sakuga-button',
    how: 'Click it.',
    builder: (said) => SkButtonDemo(said: said),
  ),
  _Item(
    id: 'button',
    name: 'Secondary button',
    tag: 'sakuga-button',
    how: 'Click it.',
    builder: (said) => SkButtonDemo(secondary: true, said: said),
  ),
  _Item(
    id: 'toggle',
    name: 'Toggle',
    tag: 'sakuga-toggle',
    how: 'Flip it, then flip it back.',
    builder: (said) => SkToggleDemo(said: said),
  ),
  _Item(
    id: 'slider',
    name: 'Slider',
    tag: 'sakuga-slider',
    how: 'Drag it fast, and let go while it is moving.',
    builder: (said) => SkSliderDemo(said: said),
  ),
  _Item(
    id: 'checkbox',
    name: 'Checkbox',
    tag: 'sakuga-checkbox',
    how: 'Tick it.',
    builder: (said) => SkCheckboxDemo(said: said),
  ),
  _Item(
    id: 'radio',
    name: 'Radio',
    tag: 'sakuga-radio',
    how: 'Pick the other one.',
    builder: (said) => SkRadioDemo(said: said),
  ),
  _Item(
    id: 'input',
    name: 'Text input',
    tag: 'sakuga-input',
    how: 'Click it and type.',
    builder: (said) => SkInputDemo(said: said),
  ),
  _Item(
    id: 'tabs',
    name: 'Tabs',
    tag: 'sakuga-tabs',
    how: 'Pick another tab, or use the arrow keys.',
    builder: (said) => SkTabsDemo(said: said),
  ),
  _Item(
    id: 'progress',
    name: 'Progress',
    tag: 'sakuga-progress',
    how: 'It plays a load by itself, in surges. Click it to start again.',
    wide: true,
    builder: (said) => SkProgressDemo(said: said),
  ),
  _Item(
    id: 'rating',
    name: 'Rating',
    tag: 'sakuga-rating',
    how: 'Give it five.',
    builder: (said) => SkRatingDemo(said: said),
  ),
  _Item(
    id: 'toast',
    name: 'Toast',
    tag: 'sakuga-toast',
    how: 'Press Save.',
    builder: (said) => SkToastDemo(said: said),
  ),
  _Item(
    id: 'tooltip',
    name: 'Tooltip',
    tag: 'sakuga-tooltip',
    how: 'Hover, focus or tap the button.',
    builder: (said) => SkTooltipDemo(said: said),
  ),
];

enum _Filter { all, v2, v1, sfx }

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  _Filter _filter = _Filter.all;

  bool _secVisible(String sec) => _filter == _Filter.all || _filter.name == sec;

  String _installCmd(_Item it) => 'npx shadcn add $_repo/${it.id}';

  String _agentPrompt(_Item it) => [
    'Add the Sakuga ${it.name.toLowerCase()} to my Flutter app.',
    '1. Get the reference behaviour from $_siteBase/${it.id}/ and copy the interaction feel.',
    '2. Recreate the control as a single self-contained Flutter widget.',
    '3. Its effects are drawn on one overlay over the page (SakugaFX), with spring squash-and-stretch.',
    'When you are done, show me where you put it and what listens to it.',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                if (_secVisible('v2')) ...[
                  _SecHead(
                    title: 'New in v2',
                    note: '19 new anime-reactive controls with 32 newly brushed katakana SFX',
                  ),
                  _buildGrid(context, _v2Items, isNew: true),
                ],
                if (_secVisible('v1')) ...[
                  _SecHead(
                    title: 'Classic collection',
                    note: 'The original 12 drop-in controls',
                  ),
                  _buildGrid(context, _v1Items),
                ],
                if (_secVisible('sfx')) ...[
                  _SecHead(
                    title: 'Brushed & Potrace-Traced Katakana SFX',
                    note: '38 vector manga sound-effect words — tap any word to pop it live',
                  ),
                  // Own layer: scrolling re-composites the 38 chips instead
                  // of re-painting their CustomPaints every frame.
                  const RepaintBoundary(child: _SfxBar()),
                ],
                const SizedBox(height: 44),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Effects are drawn on one canvas over the page and switch off for ',
                      ),
                      _codeSpan(context, 'prefers-reduced-motion'),
                      const TextSpan(text: '. Every colour is a '),
                      _codeSpan(context, '--sk-*'),
                      const TextSpan(text: ' variable you can override.'),
                    ],
                    style: TextStyle(
                      fontSize: 13,
                      color: Sk.mute,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  WidgetSpan _codeSpan(BuildContext context, String code) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: Sk.chip,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          code,
          style: TextStyle(
            fontSize: 12.5,
            color: Sk.text,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sakuga VFX', style: Sk.italicDisplay),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Thirty-one ordinary controls that react like anime: squash and overshoot on springs, and drawn effects (smoke, impact bursts, 3D debris cubes, Itano contrails, splashes, slashes) with 38 brushed manga sound-effect words. Every control is a single zero-dependency file.',
            style: Sk.lede,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SkPill(
              label: 'The repo on GitHub',
              trailing: const Text('↗', style: TextStyle(fontSize: 13)),
              onTap: () => _launch('$_siteBase/'),
            ),
            SkPill(
              label: '@crtvTeknologist on X',
              trailing: const Text('↗', style: TextStyle(fontSize: 13)),
              onTap: () => _launch('https://x.com/crtvTeknologist'),
            ),
            SkPill(
              label: '@finktheartist on Instagram',
              trailing: const Text('↗', style: TextStyle(fontSize: 13)),
              onTap: () => _launch('https://www.instagram.com/finktheartist/'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SkPill(
              label: 'All (31)',
              active: _filter == _Filter.all,
              onTap: () => setState(() => _filter = _Filter.all),
            ),
            SkPill(
              label: 'New in v2 (19)',
              active: _filter == _Filter.v2,
              onTap: () => setState(() => _filter = _Filter.v2),
            ),
            SkPill(
              label: 'Classic (12)',
              active: _filter == _Filter.v1,
              onTap: () => setState(() => _filter = _Filter.v1),
            ),
            SkPill(
              label: 'Katakana SFX (38)',
              active: _filter == _Filter.sfx,
              onTap: () => setState(() => _filter = _Filter.sfx),
            ),
          ],
        ),
      ],
    );
  }

  void _launch(String url) {
    // No url_launcher dependency: copy instead of navigate.
    Clipboard.setData(ClipboardData(text: url));
    SakugaFX.instance
      ..sfx('shu', SakugaFX.instance.at(context, 0.5, 0.5), size: 44)
      ..puffs(const Offset(24, 24), n: 2, size: 10);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Link copied: $url',
          style: const TextStyle(fontFamily: Sk.fontFamily),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<_Item> items, {
    bool isNew = false,
  }) {
    return LayoutBuilder(
      builder: (context, cons) {
        final width = cons.maxWidth;
        final cols = math.max(1, ((width + 18) / (310 + 18)).floor());
        final cardW = (width - (cols - 1) * 18) / cols;
        return Wrap(
          spacing: 18,
          runSpacing: 18,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            for (final it in items)
              _Card(
                item: it,
                width: it.wide && cols > 1 ? cardW * 2 + 18 : cardW,
                isNew: isNew,
                installCmd: _installCmd(it),
                agentPrompt: _agentPrompt(it),
                onLaunch: _launch,
              ),
          ],
        );
      },
    );
  }
}

// ───────────────────────────── section head ────────────────────────────────

class _SecHead extends StatelessWidget {
  const _SecHead({required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(title, style: Sk.secHead),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              note,
              style: TextStyle(
                fontSize: 13,
                color: Sk.mute,
                fontFamily: Sk.fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── gallery card ────────────────────────────────

class _Card extends StatefulWidget {
  const _Card({
    required this.item,
    required this.width,
    required this.isNew,
    required this.installCmd,
    required this.agentPrompt,
    required this.onLaunch,
  });

  final _Item item;
  final double width;
  final bool isNew;
  final String installCmd;
  final String agentPrompt;
  final void Function(String url) onLaunch;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  String _said = '';

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    // Own layer: an animating control repaints only its card, not the page.
    return RepaintBoundary(
      child: Container(
        width: widget.width,
        decoration: BoxDecoration(
          border: Border.all(color: Sk.line, width: 1.5),
          borderRadius: BorderRadius.circular(18),
          color: Sk.page,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(
                    it.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Sk.text,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                  if (widget.isNew)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Sk.newBg,
                        border: Border.all(color: Sk.newBorder),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'NEW',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: Sk.acc,
                          fontFamily: Sk.fontFamily,
                        ),
                      ),
                    ),
                  Text(
                    '<${it.tag}>',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Sk.mute,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 3, 16, 0),
              child: Text(
                it.how,
                style: TextStyle(
                  fontSize: 13,
                  color: Sk.mute,
                  fontFamily: Sk.fontFamily,
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(minHeight: it.tall ? 295 : 230),
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: it.top ? 38 : 26,
                bottom: 26,
              ),
              alignment: it.top ? Alignment.topCenter : Alignment.center,
              child: it.builder((s) => setState(() => _said = s)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 20,
                child: Center(
                  child: Text(
                    _said,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Sk.mute,
                      fontFamily: Sk.fontFamily,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Sk.line, width: 1.5)),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  SkPill(
                    label: 'Docs and demo',
                    height: 30,
                    fontSize: 12.5,
                    onTap: () => widget.onLaunch('$_siteBase/${it.id}/'),
                  ),
                  SkPill(
                    label: 'Copy install',
                    height: 30,
                    fontSize: 12.5,
                    onTap: () => _copyIt(widget.installCmd, true),
                  ),
                  SkPill(
                    label: 'Copy a prompt for your agent',
                    height: 30,
                    fontSize: 12.5,
                    onTap: () => _copyIt(widget.agentPrompt, false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyIt(String text, bool isCmd) {
    Clipboard.setData(ClipboardData(text: text));
    setState(() => _said = isCmd ? 'Install command copied' : 'Prompt copied');
    final fx = SakugaFX.instance;
    final c = fx.at(context, 0.5, 0.95);
    fx.ticks(c, dir: -1.2, n: 3, r: 3, len: 11);
  }
}

// ───────────────────────────── katakana bar ────────────────────────────────

class _SfxBar extends StatelessWidget {
  const _SfxBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        border: Border.all(color: Sk.line, width: 1.5),
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
      ),
      child: LayoutBuilder(
        builder: (context, cons) {
          final cols = math.max(1, ((cons.maxWidth + 10) / (112 + 10)).floor());
          final chipW = (cons.maxWidth - (cols - 1) * 10) / cols;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (id, jp, style) in SakugaFX.sfxBarEntries)
                _SfxChip(id: id, jp: jp, style: style, width: chipW),
            ],
          );
        },
      ),
    );
  }
}

class _SfxChip extends StatelessWidget {
  const _SfxChip({
    required this.id,
    required this.jp,
    required this.style,
    required this.width,
  });

  final String id;
  final String jp;
  final String style;
  final double width;

  @override
  Widget build(BuildContext context) {
    final hollow = style == 'hollow';
    final dotted = style == 'dotted';
    return GestureDetector(
      onTap: () {
        final fx = SakugaFX.instance;
        final pt = fx.at(context, 0.5, 0.2);
        fx.sfx(
          id,
          Offset(pt.dx, pt.dy - 26),
          size: 118,
          hollow: hollow,
          dotted: dotted,
        );
        fx.ticks(pt + const Offset(42, -24), dir: -0.6, n: 3, r: 4, len: 12);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Sk.line, width: 1.5),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
          ),
          child: Column(
            children: [
              KatakanaView(id, width: math.min(96, width - 14), height: 44),
              const SizedBox(height: 6),
              Text(
                '$id · $jp',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Sk.mute,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
