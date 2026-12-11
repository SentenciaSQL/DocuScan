import 'dart:async';

import 'package:docuscan/core/extensions/context_ext.dart';
import 'package:material_ui/material_ui.dart';

Future<T> showProgressTask<T>({
  required BuildContext context,
  required String title,
  required Future<T> Function(void Function(String label, double value) report)
  task,
}) async {
  final completer = Completer<T>();
  var label = 'Working…';
  var value = 0.0;
  var started = false;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          if (!started) {
            started = true;
            Future<void>(() async {
              try {
                final result = await task((nextLabel, nextValue) {
                  if (dialogContext.mounted) {
                    setState(() {
                      label = nextLabel;
                      value = nextValue;
                    });
                  }
                });
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (!completer.isCompleted) completer.complete(result);
              } catch (error, stack) {
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (!completer.isCompleted) {
                  completer.completeError(error, stack);
                }
              }
            });
          }
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: value == 0 ? null : value),
                const SizedBox(height: 16),
                Text(label, style: context.texts.bodyMedium),
              ],
            ),
          );
        },
      );
    },
  );

  return completer.future;
}
