import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/timer/focus_timer.dart';

/// Her saniye yeniden çizer. Süreyi saymaz: her çizimde güncel saati verir.
class TickBuilder extends ConsumerStatefulWidget {
  const TickBuilder({super.key, required this.builder, this.onTick});

  final Widget Function(BuildContext context, DateTime now) builder;
  final VoidCallback? onTick;

  @override
  ConsumerState<TickBuilder> createState() => _TickBuilderState();
}

class _TickBuilderState extends ConsumerState<TickBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      widget.onTick?.call();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, ref.read(clockProvider)());
}
