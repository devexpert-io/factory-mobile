import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Semantic pill badge matching Section 9.2 triads (text / background / border).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  factory StatusBadge.fromTuple((String, StatusTone) pair, {Key? key, IconData? icon}) {
    return StatusBadge(
      key: key,
      label: pair.$1,
      tone: pair.$2,
      icon: icon,
    );
  }

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = StatusPalette.forTone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(FactoryCampusTheme.pillRadius),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: palette.text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: palette.text,
            ),
          ),
        ],
      ),
    );
  }
}
