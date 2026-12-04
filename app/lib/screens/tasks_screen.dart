import 'package:flutter/material.dart';
import '../api_extra.dart';
import '../theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Map<String, dynamic>> _teams = [];
  List<Map<String, dynamic>> _tasks = [];
  Map<String, dynamic>? _team;
  String _filter = 'todo';
  bool _loading = true;

  static const _labels = {'todo': 'To do', 'in_progress': 'In progress', 'done': 'Done'};
  static const _prio = {
    'high': [Color(0xFF3A1F2E), Color(0xFFFF9A9A)],
    'medium': [Color(0xFF3A3320), Color(0xFFF3D58A)],
    'low': [Color(0xFF173A30), Color(0xFF7FE3B0)],
  };

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  void _err(Object e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
  }

  Future<void> _loadTeams() async {
    try {
      final t = (await Api2.teams()).cast<Map<String, dynamic>>();
      Map<String, dynamic>? cur;
      for (final x in t) { if (_team != null && x['id'] == _team!['id']) cur = x; }
      cur ??= t.isEmpty ? null : t.first;
      setState(() { _teams = t; _team = cur; _loading = false; });
      await _loadTasks();
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadTasks() async {
    if (_team == null) return;
    try {
      final t = await Api2.tasks(_team!['id'] as String);
      if (mounted) setState(() => _tasks = t.cast<Map<String, dynamic>>());
    } catch (e) { _err(e); }
  }

  Future<String?> _ask(String title, String hint) async {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.card,
        title: Text(title),
        content: TextField(controller: c, autofocus: true, decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _createTeam() async {
    final n = await _ask('New team', 'Team name');
    if (n == null || n.length < 2) return;
    try { await Api2.createTeam(n); await _loadTeams(); } catch (e) { _err(e); }
  }

  Future<void> _addMember() async {
    final e = await _ask('Add member', 'Their email (must have an account)');
    if (e == null || e.isEmpty || _team == null) return;
    try { await Api2.addMember(_team!['id'] as String, e); await _loadTeams(); } catch (x) { _err(x); }
  }

  Future<void> _addTask() async {
    final title = TextEditingController();
    String priority = 'medium';
    String? assignee;
    final members = (_team!['members'] as List).cast<Map<String, dynamic>>();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.card,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(controller: title, autofocus: true, decoration: const InputDecoration(hintText: 'Task title')),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final p in ['low', 'medium', 'high'])
                ChoiceChip(label: Text(p), selected: priority == p, onSelected: (_) => set(() => priority = p)),
            ]),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              value: assignee,
              decoration: const InputDecoration(hintText: 'Assign to'),
              dropdownColor: C.card,
              items: [
                const DropdownMenuItem(value: null, child: Text('Unassigned')),
                for (final m in members) DropdownMenuItem(value: m['id'] as String, child: Text(m['name'] as String)),
              ],
              onChanged: (v) => set(() => assignee = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.bg),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Create task', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
    if (ok != true || title.text.trim().isEmpty) return;
    try {
      await Api2.createTask(_team!['id'] as String, title.text.trim(), priority, assigneeId: assignee);
      await _loadTasks();
    } catch (e) { _err(e); }
  }

  Future<void> _changeStatus(Map<String, dynamic> t) async {
    final s = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: C.card,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final e in _labels.entries)
            ListTile(
              title: Text(e.value),
              trailing: t['status'] == e.key ? const Icon(Icons.check, color: C.gold) : null,
              onTap: () => Navigator.pop(ctx, e.key),
            ),
        ]),
      ),
    );
    if (s == null || s == t['status']) return;
    try { await Api2.setStatus(t['id'] as String, s); await _loadTasks(); } catch (e) { _err(e); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_team == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Team Tasks', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700))),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Create a team to start managing tasks.', style: TextStyle(color: C.muted)),
            const SizedBox(height: 16),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.bg), onPressed: _createTeam, child: const Text('Create team')),
          ]),
        ),
      );
    }
    final done = _tasks.where((t) => t['status'] == 'done').length;
    final prog = _tasks.where((t) => t['status'] == 'in_progress').length;
    final pct = _tasks.isEmpty ? 0.0 : done / _tasks.length;
    final shown = _tasks.where((t) => t['status'] == _filter).toList();
    return Scaffold(
      appBar: AppBar(
        title: DropdownButton<String>(
          value: _team!['id'] as String,
          underline: const SizedBox(),
          dropdownColor: C.card,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: C.text),
          items: [for (final t in _teams) DropdownMenuItem(value: t['id'] as String, child: Text(t['name'] as String))],
          onChanged: (id) { setState(() => _team = _teams.firstWhere((t) => t['id'] == id)); _loadTasks(); },
        ),
        actions: [
          IconButton(tooltip: 'Add member', icon: const Icon(Icons.person_add_alt, color: C.muted), onPressed: _addMember),
          IconButton(tooltip: 'New team', icon: const Icon(Icons.group_add_outlined, color: C.muted), onPressed: _createTeam),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          backgroundColor: C.gold, foregroundColor: C.bg, tooltip: 'New task', onPressed: _addTask, child: const Icon(Icons.add)),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 90), children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: C.violet),
              gradient: const LinearGradient(colors: [Color(0xFF3B2A8F), Color(0xFF6A4DE0)]),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${(_team!['members'] as List).length} members', style: const TextStyle(color: Color(0xFFDAD2FF))),
                Text('${(pct * 100).round()}%', style: const TextStyle(color: Color(0xFFDAD2FF))),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: const Color(0xFF2A2070), valueColor: const AlwaysStoppedAnimation(C.gold)),
              ),
              const SizedBox(height: 12),
              Text('$done done  ·  $prog in progress  ·  ${_tasks.length} total'),
            ]),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final e in _labels.entries)
              ChoiceChip(
                label: Text('${e.value} ${_tasks.where((t) => t['status'] == e.key).length}'),
                selected: _filter == e.key,
                onSelected: (_) => setState(() => _filter = e.key),
              ),
          ]),
          const SizedBox(height: 12),
          if (shown.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Nothing here.', style: TextStyle(color: C.muted)))),
          for (final t in shown)
            GestureDetector(
              onTap: () => _changeStatus(t),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _prio[t['priority']]![0], borderRadius: BorderRadius.circular(99)),
                    child: Text((t['priority'] as String)[0].toUpperCase() + (t['priority'] as String).substring(1),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _prio[t['priority']]![1])),
                  ),
                  const SizedBox(height: 10),
                  Text(t['title'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 12),
                  Row(children: [
                    if (t['assignee'] != null) ...[Avatar(t['assignee']['name'] as String, size: 28), const SizedBox(width: 8), Text(t['assignee']['name'] as String, style: const TextStyle(color: C.muted, fontSize: 13))]
                    else const Text('Unassigned', style: TextStyle(color: C.muted, fontSize: 13)),
                    const Spacer(),
                    const Text('Tap to change status', style: TextStyle(color: C.muted, fontSize: 11)),
                  ]),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
