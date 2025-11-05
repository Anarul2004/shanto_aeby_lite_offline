import 'package:flutter/material.dart';

void main() => runApp(const ShantoAebyLiteOffline());

class ShantoAebyLiteOffline extends StatelessWidget {
  const ShantoAebyLiteOffline({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shanto Aeby Lite (Offline)',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      home: const _Gate(),
    );
  }
}

class _Gate extends StatefulWidget {
  const _Gate({super.key});
  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  final store = InMemoryStore.seed();
  User? current;

  @override
  Widget build(BuildContext context) {
    if (current == null) {
      return LoginScreen(onLogin: (u) => setState(() => current = u));
    }
    return HomeShell(
      store: store,
      me: current!,
      onLogout: () => setState(() => current = null),
    );
  }
}

class HomeShell extends StatefulWidget {
  final InMemoryStore store;
  final User me;
  final VoidCallback onLogout;
  const HomeShell({super.key, required this.store, required this.me, required this.onLogout});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shanto Aeby Lite'),
        actions: [IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout))],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), selectedIcon: Icon(Icons.add_box), label: 'Post'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      body: IndexedStack(
        index: index,
        children: [
          FeedScreen(store: widget.store),
          CreatePostScreen(store: widget.store, me: widget.me, onPosted: () => setState(() {})),
          ProfileScreen(me: widget.me),
        ],
      ),
    );
  }
}

/// ---------------- Data ----------------
class InMemoryStore {
  final Map<String, User> users = {};
  final List<Post> posts = [];
  InMemoryStore();
  factory InMemoryStore.seed() {
    final s = InMemoryStore();
    final u1 = User(id: 'u1', name: 'Shanto', avatar: 'S');
    final u2 = User(id: 'u2', name: 'Aeby', avatar: 'A');
    s.users[u1.id] = u1;
    s.users[u2.id] = u2;
    s.posts.addAll([
      Post(id: 'p1', authorId: u1.id, text: 'স্বাগতম! Offline ডেমো চলছে।', createdAt: DateTime.now().subtract(const Duration(minutes: 4))),
      Post(id: 'p2', authorId: u2.id, text: 'ডেটা লাগে না, লাইট ও দ্রুত।', createdAt: DateTime.now().subtract(const Duration(minutes: 2))),
    ]);
    return s;
  }
  void addUser(User u) => users[u.id] = u;
  User? userById(String id) => users[id];
  void addPost(Post p) => posts.insert(0, p);
}

class User {
  final String id;
  final String name;
  final String avatar;
  String bio;
  User({required this.id, required this.name, required this.avatar, this.bio = ''});
}

class Post {
  final String id;
  final String authorId;
  final String text;
  final DateTime createdAt;
  int likes;
  Post({required this.id, required this.authorId, required this.text, required this.createdAt, this.likes = 0});
}

/// ---------------- Screens ----------------
class LoginScreen extends StatefulWidget {
  final void Function(User) onLogin;
  const LoginScreen({super.key, required this.onLogin});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final nameCtrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FlutterLogo(size: 72),
                  const SizedBox(height: 12),
                  const Text(
                    'Shanto Aeby Lite (Offline)',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'আপনার নাম লিখুন')),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;
                      final id = name.toLowerCase().replaceAll(RegExp(r'\\s+'), '_');
                      final user = User(id: id, name: name, avatar: name[0].toUpperCase());
                      widget.onLogin(user);
                    },
                    child: const Text('Continue'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FeedScreen extends StatelessWidget {
  final InMemoryStore store;
  const FeedScreen({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final posts = store.posts;
    return RefreshIndicator(
      onRefresh: () async => Future<void>.delayed(const Duration(milliseconds: 500)),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const Divider(height: 0),
        itemBuilder: (_, i) {
          final p = posts[i];
          final u = store.userById(p.authorId);
          return ListTile(
            leading: _AvatarCircle(text: u?.avatar ?? '?'),
            title: Text(u?.name ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.text),
                const SizedBox(height: 4),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                      onPressed: () {
                        p.likes++;
                        (context as Element).markNeedsBuild();
                      },
                    ),
                    Text('${p.likes}'),
                    const SizedBox(width: 8),
                    Text(_timeAgo(p.createdAt), style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final InMemoryStore store;
  final User me;
  final VoidCallback onPosted;
  const CreatePostScreen({super.key, required this.store, required this.me, required this.onPosted});
  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}
class _CreatePostScreenState extends State<CreatePostScreen> {
  final c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _AvatarCircle(text: widget.me.avatar),
            title: Text(widget.me.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('আপনার কী ভাবনা?'),
          ),
          const SizedBox(height: 6),
          TextField(controller: c, minLines: 3, maxLines: 6, decoration: const InputDecoration(hintText: 'একটি পোস্ট লিখুন...')),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              final txt = c.text.trim();
              if (txt.isEmpty) return;
              final now = DateTime.now();
              widget.store.addPost(
                Post(id: 'p_${now.millisecondsSinceEpoch}', authorId: widget.me.id, text: txt, createdAt: now),
              );
              c.clear();
              widget.onPosted();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('পোস্ট করা হয়েছে')));
            },
            icon: const Icon(Icons.send),
            label: const Text('Post'),
          )
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final User me;
  const ProfileScreen({super.key, required this.me});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  final bio = TextEditingController();
  @override
  Widget build(BuildContext context) {
    bio.text = widget.me.bio;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: _AvatarCircle(text: widget.me.avatar, size: 48)),
        const SizedBox(height: 8),
        Text(widget.me.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        TextField(controller: bio, decoration: const InputDecoration(labelText: 'Bio')),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            widget.me.bio = bio.text;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// --------------- UI helpers ---------------
class _AvatarCircle extends StatelessWidget {
  final String text;
  final double size;
  const _AvatarCircle({required this.text, this.size = 20});
  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

String _timeAgo(DateTime dt) {
  final d = DateTime.now().difference(dt);
  if (d.inMinutes < 1) return 'এখনই';
  if (d.inMinutes < 60) return '${d.inMinutes} মিনিট আগে';
  if (d.inHours < 24) return '${d.inHours} ঘণ্টা আগে';
  return '${d.inDays} দিন আগে';
}
