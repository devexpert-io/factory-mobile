import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Lightweight pure-Flutter Markdown renderer for lesson content.
///
/// Supports `#`, `##`, `###` headings, fenced code blocks, bullet and numbered
/// lists, blockquotes, and inline `**bold**`, `*italic*`, and `` `code` `` spans.
class MarkdownContent extends StatelessWidget {
  const MarkdownContent({
    super.key,
    required this.markdown,
  });

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final blocks = _parseBlocks(markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++) ...<Widget>[
          _buildBlock(context, blocks[i]),
          if (i < blocks.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildBlock(BuildContext context, _MdBlock block) {
    final textTheme = Theme.of(context).textTheme;
    switch (block.type) {
      case _MdBlockType.heading1:
        return Text(
          block.text,
          style: textTheme.headlineMedium?.copyWith(fontSize: 20, height: 1.3),
        );
      case _MdBlockType.heading2:
        return Text(
          block.text,
          style: textTheme.titleLarge,
        );
      case _MdBlockType.heading3:
        return Text(
          block.text,
          style: textTheme.titleMedium,
        );
      case _MdBlockType.codeBlock:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(FactoryCampusTheme.controlRadius),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              block.text,
              style: FactoryCampusTheme.monoStyle.copyWith(
                fontSize: 13,
                height: 1.5,
                color: const Color(0xFFE2E8F0),
              ),
            ),
          ),
        );
      case _MdBlockType.blockquote:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.primary50,
            border: Border(
              left: BorderSide(color: AppColors.primary600, width: 3),
            ),
          ),
          child: Text.rich(
            _parseInline(block.text, textTheme.bodyMedium!),
          ),
        );
      case _MdBlockType.bulletItem:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 6, right: 10),
              child: Icon(Icons.circle, size: 6, color: AppColors.primary600),
            ),
            Expanded(
              child: Text.rich(
                _parseInline(block.text, textTheme.bodyMedium!),
              ),
            ),
          ],
        );
      case _MdBlockType.numberedItem:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 24,
              child: Text(
                '${block.prefix}.',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary600,
                ),
              ),
            ),
            Expanded(
              child: Text.rich(
                _parseInline(block.text, textTheme.bodyMedium!),
              ),
            ),
          ],
        );
      case _MdBlockType.paragraph:
        return Text.rich(
          _parseInline(block.text, textTheme.bodyMedium!),
        );
    }
  }

  List<_MdBlock> _parseBlocks(String source) {
    final lines = source.replaceAll('\r\n', '\n').split('\n');
    final blocks = <_MdBlock>[];
    var i = 0;

    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      if (trimmed.startsWith('```')) {
        final codeLines = <String>[];
        i++;
        while (i < lines.length && !lines[i].trim().startsWith('```')) {
          codeLines.add(lines[i]);
          i++;
        }
        if (i < lines.length) {
          i++;
        }
        blocks.add(
          _MdBlock(
            type: _MdBlockType.codeBlock,
            text: codeLines.join('\n'),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('### ')) {
        blocks.add(_MdBlock(
          type: _MdBlockType.heading3,
          text: trimmed.substring(4).trim(),
        ));
        i++;
        continue;
      }
      if (trimmed.startsWith('## ')) {
        blocks.add(_MdBlock(
          type: _MdBlockType.heading2,
          text: trimmed.substring(3).trim(),
        ));
        i++;
        continue;
      }
      if (trimmed.startsWith('# ')) {
        blocks.add(_MdBlock(
          type: _MdBlockType.heading1,
          text: trimmed.substring(2).trim(),
        ));
        i++;
        continue;
      }

      if (trimmed.startsWith('> ')) {
        blocks.add(_MdBlock(
          type: _MdBlockType.blockquote,
          text: trimmed.substring(2).trim(),
        ));
        i++;
        continue;
      }

      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        blocks.add(_MdBlock(
          type: _MdBlockType.bulletItem,
          text: trimmed.substring(2).trim(),
        ));
        i++;
        continue;
      }

      final numberedMatch = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(trimmed);
      if (numberedMatch != null) {
        blocks.add(_MdBlock(
          type: _MdBlockType.numberedItem,
          prefix: numberedMatch.group(1),
          text: numberedMatch.group(2)!.trim(),
        ));
        i++;
        continue;
      }

      // Accumulate contiguous paragraph lines.
      final paragraph = <String>[trimmed];
      i++;
      while (i < lines.length) {
        final next = lines[i].trim();
        if (next.isEmpty ||
            next.startsWith('#') ||
            next.startsWith('```') ||
            next.startsWith('> ') ||
            next.startsWith('- ') ||
            next.startsWith('* ') ||
            RegExp(r'^\d+\.\s+').hasMatch(next)) {
          break;
        }
        paragraph.add(next);
        i++;
      }
      blocks.add(
        _MdBlock(type: _MdBlockType.paragraph, text: paragraph.join(' ')),
      );
    }

    return blocks;
  }

  TextSpan _parseInline(String text, TextStyle baseStyle) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'(`[^`]+`|\*\*[^*]+\*\*|\*[^*]+\*)');
    var start = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('`') && token.endsWith('`')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: FactoryCampusTheme.monoStyle.copyWith(
              fontSize: 13,
              backgroundColor: AppColors.surfaceSubtle,
              color: AppColors.primary700,
            ),
          ),
        );
      } else if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      start = match.end;
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return TextSpan(style: baseStyle, children: spans);
  }
}

enum _MdBlockType {
  heading1,
  heading2,
  heading3,
  codeBlock,
  blockquote,
  bulletItem,
  numberedItem,
  paragraph,
}

class _MdBlock {
  const _MdBlock({
    required this.type,
    required this.text,
    this.prefix,
  });

  final _MdBlockType type;
  final String text;
  final String? prefix;
}
