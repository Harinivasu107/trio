import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api.dart';
import '../socket_service.dart';
import '../theme.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  List<dynamic> _convs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    final s = SocketService.socket;
    s.on('message:new', (_) => _load());
    s.on('conversation:new', (_) => _load());
  }

  @override
  void dispose() {
    SocketService.socket.off('message:new');
    SocketService.socket.off('conversation:new');
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final c = await Api.conversations();
      if (mounted) setState(() { _convs = c; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _title(Map c) {
    if (c['isGroup'] == true) return (c['title'] ?? 'Group') as String;
    final others = (c['members'] as List).where((m) => m['id'] != Session.userId);
    return others.isEmpty ? 'Me' : others.first['name'] as String;
  }

  Future<void> _newChat() async {
    final ctrl = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: C.card,
        title: const Text('New chat'),
        content: TextField(controller: ctrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: "Friend's email")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Start')),
        ],
      ),
    );
    if (email == null || email.isEmpty) return;
    try {
      final u = await Api.lookup(email);
      if (u == null) throw ApiException('No user with that email');
      final conv = await Api.startChat(u['id'] as String);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(conversation: conv)));
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Trio', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          actions: [
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout, color: C.muted),
              onPressed: () async {
                SocketService.disconnect();
                await Session.clear();
                if (!mounted) return;
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: C.gold,
          foregroundColor: C.bg,
          tooltip: 'New chat',
          onPressed: _newChat,
          child: const Icon(Icons.edit),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _convs.isEmpty
                ? const Center(child: Text('No chats yet. Tap + to start one.', style: TextStyle(color: C.muted)))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _convs.length,
                      itemBuilder: (_, i) {
                        final c = _convs[i] as Map<String, dynamic>;
                        final last = c['lastMessage'] as Map<String, dynamic>?;
                        final t = _title(c);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          leading: Avatar(t),
                          title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(last?['body'] ?? 'Say hi', maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: C.muted)),
                          trailing: last == null
                              ? null
                              : Text(DateFormat.Hm().format(DateTime.parse(last['createdAt'] as String).toLocal()),
                                  style: const TextStyle(color: C.muted, fontSize: 12)),
                          onTap: () async {
                            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(conversation: c)));
                            _load();
                          },
                        );
                      },
                    ),
                  ),
      );
}
