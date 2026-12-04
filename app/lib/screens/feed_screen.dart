import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../api.dart';
import '../api_extra.dart';
import '../theme.dart';
import 'story_viewer.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _stories = [];
  bool _loading = true;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _err(Object e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait([Api2.posts(), Api2.stories()]);
      if (mounted) {
        setState(() {
          _posts = r[0].cast<Map<String, dynamic>>();
          _stories = r[1].cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addStory() async {
    try {
      final f = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      if (f == null) return;
      final path = await Api2.uploadImage(f.path);
      await Api2.createStory(path);
      _load();
    } catch (e) { _err(e); }
  }

  Future<void> _compose() async {
    final ctrl = TextEditingController();
    String? imagePath;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.card,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: ctrl, autofocus: true, maxLength: 500, maxLines: 4, decoration: const InputDecoration(hintText: "What's happening?")),
            if (imagePath != null)
              Stack(children: [
                ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(imagePath!), height: 140, width: double.infinity, fit: BoxFit.cover)),
                Positioned(right: 4, top: 4, child: IconButton(tooltip: 'Remove photo', icon: const Icon(Icons.cancel), onPressed: () => set(() => imagePath = null))),
              ]),
            Row(children: [
              IconButton(
                tooltip: 'Add photo',
                icon: const Icon(Icons.image_outlined, color: C.gold),
                onPressed: () async {
                  final f = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
                  if (f != null) set(() => imagePath = f.path);
                },
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.bg),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Post', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ]),
        ),
      ),
    );
    if (ok != true || (ctrl.text.trim().isEmpty && imagePath == null)) return;
    try {
      final url = imagePath == null ? null : await Api2.uploadImage(imagePath!);
      await Api2.createPost(ctrl.text, imageUrl: url);
      _load();
    } catch (e) { _err(e); }
  }

  Future<void> _like(int i) async {
    try {
      final r = await Api2.like(_posts[i]['id'] as String);
      setState(() { _posts[i]['likeCount'] = r['likeCount']; _posts[i]['likedByMe'] = r['likedByMe']; });
    } catch (_) {}
  }

  Widget _storyBubble(String name, VoidCallback onTap, {bool add = false}) => Padding(
        padding: const EdgeInsets.only(right: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: add ? null : const LinearGradient(colors: [C.violet, C.gold]), color: add ? C.line : null),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(shape: BoxShape.circle, color: C.bg),
                child: add
                    ? const CircleAvatar(radius: 26, backgroundColor: C.card, child: Icon(Icons.add, color: C.gold))
                    : Avatar(name, size: 52),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(width: 64, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: C.muted))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Feed', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700))),
        floatingActionButton: FloatingActionButton(
            backgroundColor: C.gold, foregroundColor: C.bg, tooltip: 'New post', onPressed: _compose, child: const Icon(Icons.add)),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 90), children: [
                  SizedBox(
                    height: 100,
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      _storyBubble('Add story', _addStory, add: true),
                      for (final g in _stories)
                        _storyBubble(
                          g['author']['id'] == Session.userId ? 'Your story' : g['author']['name'] as String,
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => StoryViewer(group: g))),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  if (_posts.isEmpty) const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('No posts yet. Share the first one.', style: TextStyle(color: C.muted)))),
                  for (var i = 0; i < _posts.length; i++) _postCard(i),
                ]),
              ),
      );

  Widget _postCard(int i) {
    final p = _posts[i];
    final liked = p['likedByMe'] == true;
    final body = p['body'] as String;
    final img = p['imageUrl'] as String?;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Avatar(p['author']['name'] as String, size: 40),
          const SizedBox(width: 10),
          Text(p['author']['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        if (body.isNotEmpty) ...[const SizedBox(height: 12), Text(body, style: const TextStyle(fontSize: 15, height: 1.5))],
        if (img != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(Api2.mediaUrl(img), width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(height: 120, child: Center(child: Icon(Icons.broken_image, color: C.muted)))),
          ),
        ],
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _like(i),
          icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? C.gold : C.muted, size: 20),
          label: Text('${p['likeCount']}', style: const TextStyle(color: C.muted)),
        ),
      ]),
    );
  }
}
