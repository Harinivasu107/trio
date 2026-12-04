import 'dart:async';
import 'package:flutter/material.dart';
import '../api_extra.dart';
import '../theme.dart';

class StoryViewer extends StatefulWidget {
  final Map<String, dynamic> group;
  const StoryViewer({super.key, required this.group});
  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> {
  int _i = 0;
  Timer? _t;
  List get _items => widget.group['items'] as List;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  void _arm() {
    _t?.cancel();
    _t = Timer(const Duration(seconds: 5), _next);
  }

  void _next() {
    if (_i < _items.length - 1) {
      setState(() => _i++);
      _arm();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _prev() {
    if (_i > 0) setState(() => _i--);
    _arm();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_i] as Map<String, dynamic>;
    final name = widget.group['author']['name'] as String;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (d) => d.localPosition.dx > MediaQuery.of(context).size.width / 2 ? _next() : _prev(),
        child: Stack(fit: StackFit.expand, children: [
          Image.network(Api2.mediaUrl(item['mediaUrl'] as String), fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: C.muted, size: 48))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  for (var k = 0; k < _items.length; k++)
                    Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(color: k <= _i ? C.gold : Colors.white24, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Avatar(name, size: 36),
                  const SizedBox(width: 10),
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
                ]),
              ]),
            ),
          ),
          if ((item['caption'] as String?)?.isNotEmpty == true)
            Positioned(
              left: 20, right: 20, bottom: 40,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
                child: Text(item['caption'] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
              ),
            ),
        ]),
      ),
    );
  }
}
