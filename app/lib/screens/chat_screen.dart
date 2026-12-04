import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api.dart';
import '../socket_service.dart';
import '../theme.dart';

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;
  const ChatScreen({super.key, required this.conversation});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _msgs = [];
  bool _typing = false;
  late final String _id = widget.conversation['id'] as String;

  String get _title {
    final c = widget.conversation;
    if (c['isGroup'] == true) return (c['title'] ?? 'Group') as String;
    final others = (c['members'] as List).where((m) => m['id'] != Session.userId);
    return others.isEmpty ? 'Me' : others.first['name'] as String;
  }

  @override
  void initState() {
    super.initState();
    Api.messages(_id).then((m) {
      if (mounted) setState(() => _msgs = m.cast<Map<String, dynamic>>());
      _toBottom();
    });
    final s = SocketService.socket;
    s.on('message:new', _onMessage);
    s.on('typing', _onTyping);
  }

  void _onMessage(dynamic data) {
    final m = Map<String, dynamic>.from(data as Map);
    if (m['conversationId'] != _id || !mounted) return;
    setState(() { _msgs.add(m); _typing = false; });
    _toBottom();
  }

  void _onTyping(dynamic data) {
    final d = data as Map;
    if (d['conversationId'] != _id || !mounted) return;
    setState(() => _typing = true);
    Future.delayed(const Duration(seconds: 2), () { if (mounted) setState(() => _typing = false); });
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      });

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    SocketService.socket.emitWithAck('message:send', {'conversationId': _id, 'body': text}, ack: (res) {
      if (res is Map && res['ok'] == false && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${res['error']}')));
      }
    });
    _input.clear();
  }

  @override
  void dispose() {
    SocketService.socket.off('message:new', _onMessage);
    SocketService.socket.off('typing', _onTyping);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(children: [
            Avatar(_title, size: 36),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              if (_typing) const Text('typing...', style: TextStyle(fontSize: 12, color: C.gold)),
            ]),
          ]),
        ),
        body: Column(children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              itemCount: _msgs.length,
              itemBuilder: (_, i) {
                final m = _msgs[i];
                final mine = m['sender']['id'] == Session.userId;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .75),
                    decoration: BoxDecoration(
                      color: mine ? C.violet : C.card,
                      border: mine ? null : Border.all(color: C.line),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(mine ? 18 : 4),
                        bottomRight: Radius.circular(mine ? 4 : 18),
                      ),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                      if (!mine && widget.conversation['isGroup'] == true)
                        Align(alignment: Alignment.centerLeft, child: Text(m['sender']['name'] as String, style: const TextStyle(color: C.gold, fontSize: 12, fontWeight: FontWeight.w600))),
                      Align(alignment: Alignment.centerLeft, child: Text(m['body'] as String, style: const TextStyle(fontSize: 15, height: 1.35))),
                      const SizedBox(height: 4),
                      Text(DateFormat.Hm().format(DateTime.parse(m['createdAt'] as String).toLocal()),
                          style: TextStyle(fontSize: 10, color: mine ? const Color(0xFFDAD2FF) : C.muted)),
                    ]),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => SocketService.socket.emit('typing', {'conversationId': _id}),
                    decoration: const InputDecoration(hintText: 'Message'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send',
                  style: IconButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.bg, minimumSize: const Size(48, 48)),
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ]),
            ),
          ),
        ]),
      );
}
