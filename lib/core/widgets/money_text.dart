import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../theme/app_theme.dart';

/// Renders an integer-cent EUR amount with `es-ES` formatting and tabular digits.
class MoneyText extends StatelessWidget {
  const MoneyText({
    super.key,
    required this.cents,
    this.style,
    this.prefix = '',
    this.useMonospace = false,
  });

  final int cents;
  final TextStyle? style;
  final String prefix;
  final bool useMonospace;

  @override
  Widget build(BuildContext context) {
    final baseStyle = useMonospace
        ? FactoryCampusTheme.monoStyle
        : FactoryCampusTheme.tabularNumberStyle;
    final effectiveStyle = baseStyle.merge(style);
    return Text(
      '$prefix${formatCentsEs(cents)}',
      style: effectiveStyle,
    );
  }
}
