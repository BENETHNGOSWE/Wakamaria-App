import 'package:flutter/material.dart';

import '../theme.dart';

/// A small pill button, used for days, rules, status and odds targets.
class Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool disabled;
  final Color? tone;
  final VoidCallback? onTap;

  const Pill({
    super.key,
    required this.label,
    this.selected = false,
    this.disabled = false,
    this.tone,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tone ?? Palette.green;
    final background = selected
        ? accent
        : (tone == null ? Palette.soft : Palette.riskSoft);
    final foreground = selected ? Colors.white : (tone ?? Palette.green);

    return Opacity(
      opacity: disabled ? 0.35 : 1,
      child: GestureDetector(
        onTap: disabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? accent : (tone == null ? Palette.border : const Color(0xFFF0DCC4)),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(

              color: foreground,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// ✓ Win / ✕ Lose / ◷ Pending
class OutcomeBadge extends StatelessWidget {
  final String outcome;
  const OutcomeBadge(this.outcome, {super.key});

  @override
  Widget build(BuildContext context) {
    final won = outcome == 'Win';
    final lost = outcome == 'Lose';
    final color = won ? Palette.win : (lost ? Palette.lose : Palette.muted);
    final background =
        won ? Palette.winSoft : (lost ? Palette.loseSoft : Palette.soft);
    final text = won ? '✓ Win' : (lost ? '✕ Lose' : '◷ Pending');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// The white card everything sits in.
class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? background;
  final Color? borderColor;

  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.background,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? Palette.card,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor ?? Palette.border),
      ),
      child: child,
    );
  }
}

/// Loading, error and empty states, in one place so they always look alike.
class StateNote extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  const StateNote(this.message, {super.key, this.isError = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 12),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isError ? Palette.lose : Palette.muted,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}

/// A horizontal row of pills that scrolls when it runs out of width.
class PillRow extends StatelessWidget {
  final List<Widget> children;
  const PillRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 7),
            children[i],
          ],
        ],
      ),
    );
  }
}
