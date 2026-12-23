import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LiveClockText extends StatefulWidget {
  const LiveClockText({super.key, this.style});

  final TextStyle? style;

  @override
  State<LiveClockText> createState() => _LiveClockTextState();
}

class _LiveClockTextState extends State<LiveClockText> {
  static final _formatter = DateFormat('MMM d, yyyy, h:mm:ss a');
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatter.format(_now),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: widget.style,
    );
  }
}
