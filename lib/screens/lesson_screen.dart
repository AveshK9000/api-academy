import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/course_data.dart';
import '../widgets/byte_story_stage.dart';

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  final Mode mode;
  final Lesson? previous, next;
  final bool isComplete, isSaved;
  final VoidCallback onComplete, onBookmark;
  final ValueChanged<Mode> onMode;
  final ValueChanged<Lesson> onOpen;
  const LessonScreen({super.key, required this.lesson, required this.mode, required this.previous, required this.next, required this.isComplete, required this.isSaved, required this.onComplete, required this.onBookmark, required this.onMode, required this.onOpen});
  @override State<LessonScreen> createState() => _LessonScreenState();
}
class _LessonScreenState extends State<LessonScreen> {
  late bool complete = widget.isComplete;
  late bool saved = widget.isSaved;
  String? selected;
  bool checked = false;

  @override Widget build(BuildContext context) {
    final l = widget.lesson;
    final explanation = widget.mode == Mode.caveman ? l.simple : l.technical;
    return Scaffold(
      appBar: AppBar(title: const Text('THE CLASSROOM', style: TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w900)), actions: [
        IconButton(tooltip: saved ? 'Remove bookmark' : 'Save lesson', onPressed: () { setState(() => saved = !saved); widget.onBookmark(); }, icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, height: 1.08)),
            const SizedBox(height: 5), Text(l.subtitle, style: const TextStyle(color: Colors.white60)),
          ])),
          if (complete) const Icon(Icons.check_circle, color: Color(0xFF8BE0CE), size: 26),
        ]),
        const SizedBox(height: 16),
        ByteStoryStage(
          lessonId: l.id,
          title: l.title,
          narrationAsset: const {'api': 'voices/api.mp3', 'client': 'voices/client.mp3', 'methods': 'voices/methods.mp3', 'json': 'voices/json.mp3', 'auth': 'voices/auth.mp3', 'testing': 'voices/testing.mp3'}[l.id],
          beats: l.id == 'api' ? const [
            StoryBeat('THE CUSTOMER ARRIVES', 'A customer wants lunch', 'They do not know how the kitchen works. They just need a way to ask for food.'),
            StoryBeat('BYTE TAKES THE ORDER', 'Byte carries the request', 'The customer gives Byte an order. Byte turns it into a clear request the kitchen can understand.'),
            StoryBeat('THE KITCHEN GETS TO WORK', 'The server handles the request', 'The kitchen checks the order, prepares the meal, and decides what result to send back.'),
            StoryBeat('THE ANSWER RETURNS', 'The response reaches the customer', 'Byte brings the result back. That is the API: a defined way for two programs to talk.'),
          ] : [
            StoryBeat('THE PROBLEM', l.title, l.simple),
            StoryBeat('BYTE EXPLAINS', 'What happens behind the scenes', l.technical),
            StoryBeat('PUT IT TO WORK', 'Try it in a real system', l.task),
          ],
        ),
        const SizedBox(height: 18),
        _label('THE IDEA'),
        Card(child: Padding(padding: const EdgeInsets.all(17), child: Text(explanation, style: const TextStyle(fontSize: 15, height: 1.55)))),
        const SizedBox(height: 15),
        _label('WHY THIS MATTERS'),
        Text(l.why, style: const TextStyle(color: Colors.white70, height: 1.5)),
        const SizedBox(height: 18),
        _label('SEE IT IN CODE'),
        _codeCard('JavaScript', l.js),
        const SizedBox(height: 9),
        _codeCard('Python', l.py),
        const SizedBox(height: 18),
        _label('YOUR TURN'),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.task, style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Try explaining it in your own words before moving on.', style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]))),
        const SizedBox(height: 18),
        _label('BYTE’S QUICK CHECK'),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.question, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.3)),
          const SizedBox(height: 9),
          ...l.options.map((option) => RadioListTile<String>(
            contentPadding: EdgeInsets.zero, dense: true, value: option, groupValue: selected,
            onChanged: checked ? null : (v) => setState(() => selected = v), title: Text(option),
          )),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: selected == null || checked ? null : () => setState(() => checked = true), child: const Text('Check answer'))),
          if (checked) Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: (selected == l.answer ? const Color(0xFF245C50) : const Color(0xFF60432C)).withOpacity(.35), borderRadius: BorderRadius.circular(15)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(selected == l.answer ? 'That’s it! High five.' : 'Not quite — let’s learn from it.', style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6), Text(l.explain, style: const TextStyle(height: 1.4)),
            if (selected != l.answer) TextButton(onPressed: () => setState(() { selected = null; checked = false; }), child: const Text('Try again')),
          ])),
        ]))),
        const SizedBox(height: 18),
        Card(child: ListTile(
          leading: const Icon(Icons.menu_book, color: Color(0xFFBDAAFF)),
          title: Text(l.resource), subtitle: const Text('Open the reference material'),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => launchUrl(Uri.parse(l.url), mode: LaunchMode.externalApplication),
        )),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () { widget.onComplete(); setState(() => complete = !complete); }, icon: Icon(complete ? Icons.check_circle : Icons.check), label: Text(complete ? 'Mark as not complete' : 'Complete lesson')),
        const SizedBox(height: 9),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: widget.previous == null ? null : () => widget.onOpen(widget.previous!), icon: const Icon(Icons.chevron_left), label: const Text('Previous'))),
          const SizedBox(width: 9),
          Expanded(child: FilledButton.icon(onPressed: widget.next == null ? null : () { if (!complete) { widget.onComplete(); setState(() => complete = true); } widget.onOpen(widget.next!); }, icon: const Icon(Icons.arrow_forward), label: Text(widget.next == null ? 'Course complete' : 'Next lesson'))),
        ]),
      ]),
    );
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(text, style: const TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900, color: Color(0xFFBDAAFF))));
  Widget _codeCard(String language, String code) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Text(language.toUpperCase(), style: const TextStyle(fontSize: 10, color: Color(0xFFD0C0FF), fontWeight: FontWeight.w900)), const Spacer(), IconButton(visualDensity: VisualDensity.compact, onPressed: () async { await Clipboard.setData(ClipboardData(text: code)); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied'))); }, icon: const Icon(Icons.copy, size: 17))]),
    SelectableText(code, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.5, color: Color(0xFFE0DBEF))),
  ])));
}
