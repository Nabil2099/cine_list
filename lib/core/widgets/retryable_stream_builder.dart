import 'package:flutter/material.dart';

import 'error_view.dart';

/// Keeps the subscription stable across parent rebuilds. Key by resource ID
/// when switching to a different document.
class RetryableStreamBuilder<T> extends StatefulWidget {
  const RetryableStreamBuilder({
    super.key,
    required this.subscribe,
    required this.builder,
    required this.label,
  });

  final Stream<T> Function() subscribe;
  final AsyncWidgetBuilder<T> builder;
  final String label;

  @override
  State<RetryableStreamBuilder<T>> createState() =>
      _RetryableStreamBuilderState<T>();
}

class _RetryableStreamBuilderState<T> extends State<RetryableStreamBuilder<T>> {
  late Stream<T> _stream = widget.subscribe();
  int _attempt = 0;

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
    key: ValueKey(_attempt),
    stream: _stream,
    builder: (context, snapshot) {
      if (!snapshot.hasError) return widget.builder(context, snapshot);
      return SingleChildScrollView(
        child: ErrorView(
          message:
              'Could not load ${widget.label}. Check your connection or access and try again.',
          onRetry: () => setState(() {
            _attempt++;
            _stream = widget.subscribe();
          }),
        ),
      );
    },
  );
}
