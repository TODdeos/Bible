import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/reference_parser.dart';
import '../../../core/utils/theme_brightness.dart';
import '../../providers/reading_provider.dart';

/// Dialog to jump to a scripture reference (Ctrl+G).
Future<void> showGoToDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    builder: (context) => const _GoToDialog(),
  );
}

class _GoToDialog extends ConsumerStatefulWidget {
  const _GoToDialog();

  @override
  ConsumerState<_GoToDialog> createState() => _GoToDialogState();
}

class _GoToDialogState extends ConsumerState<_GoToDialog> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String? _error;
  ParsedReference? _preview;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final parsed = ReferenceParser.parse(value);
    setState(() {
      _preview = parsed;
      _error = value.trim().isEmpty
          ? null
          : (parsed == null ? 'Не удалось распознать ссылку' : null);
    });
  }

  void _submit() {
    final parsed = ReferenceParser.parse(_controller.text);
    if (parsed == null) {
      setState(() => _error = 'Не удалось распознать ссылку');
      return;
    }
    ref.read(readingStateProvider.notifier).navigateToLocation(
          bookId: parsed.bookId,
          chapter: parsed.chapter,
          verse: parsed.verse,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return AlertDialog(
      title: const Text('Перейти к месту'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Напр. Ин 3:16, Пс 23, Быт 1:1',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
              onChanged: _onChanged,
              onSubmitted: (_) => _submit(),
              inputFormatters: [
                FilteringTextInputFormatter.singleLineFormatter,
              ],
            ),
            if (_preview != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                '${_preview!.bookName} ${_preview!.chapter}:${_preview!.isRange ? '${_preview!.verse}–${_preview!.endVerse}' : _preview!.verse}',
                style: AppTextStyles.uiMedium.copyWith(
                  color: AppColors.accentPrimary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Ctrl+G — открыть этот диалог',
              style: AppTextStyles.caption.copyWith(
                color: isDark
                    ? AppColors.dark.textSecondary
                    : AppColors.light.textSecondary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _preview != null ? _submit : null,
          child: const Text('Перейти'),
        ),
      ],
    );
  }
}
