import 'package:flutter/material.dart';
import '../app.dart';
import '../data/course_data.dart';
import 'lesson_screen.dart';
import 'api_lab_screen.dart';

class AcademyShell extends StatefulWidget {
  const AcademyShell({super.key});
  @override State<AcademyShell> createState() => _AcademyShellState();
}
class _AcademyShellState extends State<AcademyShell> {
  final store = AcademyStore();
  int tab = 0;
  String search = '';
  @override void initState() { super.initState(); store.load(); }
  @override void dispose() { store.dispose(); super.dispose(); }
  List<Lesson> get all => units.expand((u) => u.lessons).toList();
  Lesson get nextLesson => all.firstWhere((l) => !store.completed.contains(l.id), orElse: () => all.first);

  void open(Lesson lesson) {
    final i = all.indexWhere((l) => l.id == lesson.id);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(
      lesson: lesson, mode: store.mode,
      previous: i > 0 ? all[i - 1] : null, next: i < all.length - 1 ? all[i + 1] : null,
      isComplete: store.completed.contains(lesson.id), isSaved: store.bookmarks.contains(lesson.id),
      onComplete: () => store.toggleComplete(lesson.id), onBookmark: () => store.toggleBookmark(lesson.id),
      onMode: store.setMode, onOpen: open,
    )));
  }

  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('API ACADEMY', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 15)),
        actions: [Padding(padding: const EdgeInsets.only(right: 18), child: Center(child: Text(store.completed.length.toString() + '/' + all.length.toString(), style: const TextStyle(color: Color(0xFFBDAAFF), fontWeight: FontWeight.bold))))]),
      body: !store.loaded ? const Center(child: CircularProgressIndicator()) : IndexedStack(index: tab, children: [_home(), _course(), const ApiLabScreen(), _saved()]),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Learn'),
        NavigationDestination(icon: Icon(Icons.science_outlined), selectedIcon: Icon(Icons.science), label: 'API Lab'),
        NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.bookmark), label: 'Saved'),
      ]),
    ),
  );

  Widget _home() {
    final progress = store.completed.length / all.length;
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF49377C), Color(0xFF242B50)])),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR CREW IS WAITING', style: TextStyle(color: Color(0xFFD9CCFF), letterSpacing: 1.4, fontSize: 10, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12), const Text('Become an\nAPI builder.', style: TextStyle(fontSize: 32, height: 1.05, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9), const Text('Learn by watching Byte explain, trying it yourself, and testing what you know.', style: TextStyle(color: Colors.white70, height: 1.45)),
          const SizedBox(height: 20), ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white12, color: const Color(0xFF8BE0CE))),
          const SizedBox(height: 8), Text(store.completed.length.toString() + ' of ' + all.length.toString() + ' lessons complete', style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ])),
      const SizedBox(height: 18), _sectionTitle('PICK UP WHERE YOU LEFT OFF'), _resumeCard(),
      const SizedBox(height: 22), _sectionTitle('YOUR LEARNING STYLE'),
      Row(children: [Expanded(child: _modeCard(Mode.caveman, 'Caveman', 'Simple words + stories', Icons.sentiment_satisfied_alt)), const SizedBox(width: 10), Expanded(child: _modeCard(Mode.normal, 'Normal', 'Technical explanations', Icons.terminal))]),
      const SizedBox(height: 22), _sectionTitle('THE LEARNING PATH'), ...units.take(4).map(_unitCard),
      const SizedBox(height: 10), Card(child: ListTile(leading: const Icon(Icons.science, color: Color(0xFFBDAAFF)), title: const Text('Open the API Lab'), subtitle: const Text('Send a request and inspect a real response'), trailing: const Icon(Icons.arrow_forward), onTap: () => setState(() => tab = 2))),
    ]);
  }
  Widget _sectionTitle(String s) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(s, style: const TextStyle(fontSize: 10, letterSpacing: 1.3, color: Color(0xFFBDAAFF), fontWeight: FontWeight.w900)));
  Widget _resumeCard() => Card(child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), leading: const CircleAvatar(backgroundColor: Color(0xFF342D50), child: Icon(Icons.play_arrow_rounded, color: Color(0xFFBDAAFF))), title: Text(nextLesson.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(nextLesson.subtitle, maxLines: 2), trailing: const Icon(Icons.chevron_right), onTap: () => open(nextLesson)));
  Widget _modeCard(Mode value, String title, String desc, IconData icon) {
    final active = store.mode == value;
    return InkWell(borderRadius: BorderRadius.circular(18), onTap: () => store.setMode(value), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: active ? const Color(0xFF332B4B) : const Color(0xFF1B1A27), borderRadius: BorderRadius.circular(18), border: Border.all(color: active ? const Color(0xFFBDAAFF) : Colors.white10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: active ? const Color(0xFFD4C5FF) : Colors.white54), const SizedBox(height: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(desc, style: const TextStyle(fontSize: 11, color: Colors.white60)), if (active) const Padding(padding: EdgeInsets.only(top: 7), child: Text('SELECTED', style: TextStyle(fontSize: 9, color: Color(0xFFBDAAFF), fontWeight: FontWeight.bold)))])));
  }
  Widget _unitCard(Unit u) {
    final done = u.lessons.where((l) => store.completed.contains(l.id)).length;
    return Card(child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFF332D49), child: Icon(u.icon, color: const Color(0xFFD0C0FF))), title: Text(u.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(done.toString() + ' / ' + u.lessons.length.toString() + ' lessons'), trailing: const Icon(Icons.chevron_right), onTap: () => setState(() => tab = 1)));
  }
  Widget _course() {
    final q = search.toLowerCase().trim();
    final filtered = units.map((u) => (unit: u, lessons: u.lessons.where((l) => q.isEmpty || l.title.toLowerCase().contains(q) || l.subtitle.toLowerCase().contains(q) || u.title.toLowerCase().contains(q)).toList())).where((x) => x.lessons.isNotEmpty).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
      const Text('The curriculum', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)), const SizedBox(height: 5),
      Text(all.length.toString() + ' lessons • beginner to production', style: const TextStyle(color: Colors.white60)), const SizedBox(height: 14),
      TextField(onChanged: (v) => setState(() => search = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search a topic or lesson')), const SizedBox(height: 10),
      ...filtered.map((x) => ExpansionTile(initiallyExpanded: q.isNotEmpty, leading: CircleAvatar(backgroundColor: const Color(0xFF302A43), child: Icon(x.unit.icon, color: const Color(0xFFD0C0FF))), title: Text(x.unit.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(x.lessons.length.toString() + ' lessons • ' + x.unit.desc, maxLines: 2),
        children: x.lessons.map((l) => ListTile(leading: Icon(store.completed.contains(l.id) ? Icons.check_circle : Icons.play_circle_outline, color: store.completed.contains(l.id) ? const Color(0xFF8BE0CE) : Colors.white54), title: Text(l.title), subtitle: Text(l.subtitle), onTap: () => open(l))).toList())),
    ]);
  }
  Widget _saved() {
    final saved = all.where((l) => store.bookmarks.contains(l.id)).toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Saved lessons', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)), const SizedBox(height: 5),
      Text(saved.length.toString() + ' bookmarks', style: const TextStyle(color: Colors.white60)), const SizedBox(height: 12),
      if (saved.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('Bookmark a lesson to keep it here.'))),
      ...saved.map((l) => Card(child: ListTile(title: Text(l.title), subtitle: Text(l.subtitle), trailing: const Icon(Icons.chevron_right), onTap: () => open(l)))),
    ]);
  }
}
