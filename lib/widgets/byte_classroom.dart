import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../data/course_data.dart';

class ByteClassroom extends StatefulWidget {
  final Lesson lesson;
  final Mode mode;
  const ByteClassroom({super.key, required this.lesson, required this.mode});
  @override State<ByteClassroom> createState() => _ByteClassroomState();
}
class _ByteClassroomState extends State<ByteClassroom> with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  final AudioPlayer player = AudioPlayer();
  Duration duration = Duration.zero;
  Duration position = Duration.zero;
  bool audioAvailable = false;
  bool playing = false;
  String get narration => widget.lesson.id == 'api' ? 'api.mp3' : widget.lesson.id == 'client' ? 'client.mp3' : widget.lesson.id == 'methods' ? 'methods.mp3' : widget.lesson.id == 'json' ? 'json.mp3' : widget.lesson.id == 'auth' ? 'auth.mp3' : widget.lesson.id == 'testing' ? 'testing.mp3' : '';
  @override void initState() {
    super.initState();
    player.onDurationChanged.listen((d) { if (mounted) setState(() => duration = d); });
    player.onPositionChanged.listen((p) { if (mounted) setState(() => position = p); });
    player.onPlayerComplete.listen((_) { if (mounted) setState(() { playing = false; position = Duration.zero; }); });
    audioAvailable = narration.isNotEmpty;
  }
  @override void didUpdateWidget(covariant ByteClassroom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lesson.id != widget.lesson.id) { player.stop(); setState(() { position = Duration.zero; playing = false; }); }
  }
  @override void dispose() { motion.dispose(); player.dispose(); super.dispose(); }
  Future<void> toggleAudio() async {
    if (!audioAvailable) return;
    if (playing) { await player.pause(); setState(() => playing = false); }
    else {
      if (position == Duration.zero) await player.play(AssetSource('voices/$narration'));
      else await player.resume();
      setState(() => playing = true);
    }
  }
  @override Widget build(BuildContext context) {
    final l = widget.lesson;
    final stages = <String>[l.subtitle, l.task, l.explain];
    final phase = duration.inMilliseconds > 0 ? (position.inMilliseconds / duration.inMilliseconds * 3).floor().clamp(0, 2) : (motion.value * 3).floor().clamp(0, 2);
    final caption = stages[phase];
    return Container(
      decoration: BoxDecoration(color: const Color(0xFF201D31), borderRadius: BorderRadius.circular(26), border: Border.all(color: Colors.white10)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 4), child: Row(children: [
          const CircleAvatar(radius: 17, backgroundColor: Color(0xFF4A3D69), child: Text('B', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFE5D9FF)))),
          const SizedBox(width: 9),
          const Expanded(child: Text('BYTE’S CLASSROOM', style: TextStyle(letterSpacing: 1.1, fontSize: 10, color: Color(0xFFD4C4FF), fontWeight: FontWeight.w900))),
          Text(widget.mode == Mode.caveman ? 'CAVEMAN MODE' : 'NORMAL MODE', style: const TextStyle(fontSize: 9, color: Colors.white54, fontWeight: FontWeight.bold)),
        ])),
        SizedBox(height: 220, child: l.id == 'api'
          ? Lottie.asset('assets/animations/api.json', fit: BoxFit.contain, repeat: true, errorBuilder: (_, __, ___) => _animatedFlow(l))
          : _animatedFlow(l)),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Text(caption, key: ValueKey(caption), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, height: 1.35, fontWeight: FontWeight.w700)))),
        Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), child: Row(children: [
          IconButton(onPressed: audioAvailable ? toggleAudio : null, icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 34, color: audioAvailable ? const Color(0xFFBDAAFF) : Colors.white24)),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(audioAvailable ? (playing ? 'Byte is narrating' : 'Play Byte’s narration') : 'Narration is being prepared for this lesson', style: const TextStyle(fontSize: 11, color: Colors.white70)),
            if (audioAvailable) LinearProgressIndicator(value: duration.inMilliseconds == 0 ? 0 : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0), minHeight: 3, backgroundColor: Colors.white12, color: const Color(0xFF8BE0CE)),
          ])),
        ])),
      ]),
    );
  }
  Widget _animatedFlow(Lesson l) {
    return AnimatedBuilder(animation: motion, builder: (context, _) {
      final step = (motion.value * 3).floor().clamp(0, 2);
      final labels = [l.subtitle, l.task, l.explain];
      final icons = [Icons.person_rounded, Icons.swap_horiz_rounded, Icons.dns_rounded];
      return Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
                decoration: BoxDecoration(
                  color: i == step ? const Color(0xFF4A3D69) : const Color(0xFF2A263A),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: i == step ? const Color(0xFFBDAAFF) : Colors.white10),
                ),
                child: Column(children: [
                  Icon(icons[i], size: 29, color: i == step ? const Color(0xFFD9CCFF) : Colors.white54),
                  const SizedBox(height: 8),
                  Text(['ASK', 'PROCESS', 'ANSWER'][i], style: const TextStyle(fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w900)),
                ]),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: Text(labels[step], key: ValueKey(step), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFFDBD1F5), fontWeight: FontWeight.w700))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => Container(width: i == step ? 22 : 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: i == step ? const Color(0xFF8BE0CE) : Colors.white24, borderRadius: BorderRadius.circular(9))))),
      ]));
    });
  }
}
