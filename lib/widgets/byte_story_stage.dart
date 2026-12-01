import 'dart:math' as math;
import 'package:flutter/material.dart';\nimport 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';

/// A scene-led lesson player. The Lottie composition is the visual source of
/// truth; the timeline drives narration captions and teaching beats together.
class ByteStoryStage extends StatefulWidget {
  final String lessonId;
  final String title;
  final List<StoryBeat> beats;
  const ByteStoryStage({super.key, required this.lessonId, required this.title, required this.beats});
  @override State<ByteStoryStage> createState() => _ByteStoryStageState();
}

class _ByteStoryStageState extends State<ByteStoryStage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _playing = true;
  int _activeBeat = 0;
  final AudioPlayer _audio = AudioPlayer();\n  Duration _audioDuration = Duration.zero;\n  Duration _audioPosition = Duration.zero;\n  bool _hasNarration = false;

  @override void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..addListener(_syncBeat)
      ..repeat();
  }

  void _syncBeat() {
    final next = ((_controller.value * widget.beats.length).floor()).clamp(0, widget.beats.length - 1);
    if (next != _activeBeat && mounted) setState(() => _activeBeat = next);
  }

  @override void didUpdateWidget(covariant ByteStoryStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lessonId != widget.lessonId) {
      _activeBeat = 0;
      _controller
        ..reset()
        ..repeat();
    }
  }

  @override void dispose() { _controller.dispose(); _audio.dispose(); super.dispose(); }

  void _toggle() {
    setState(() {
      _playing = !_playing;
      if (_playing) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  @override Widget build(BuildContext context) {
    final beat = widget.beats[_activeBeat];
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF171526),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF51466D)),
        boxShadow: const [BoxShadow(color: Color(0x33211A3D), blurRadius: 28, offset: Offset(0, 14))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          child: Row(children: [
            Container(width: 34, height: 34, decoration: const BoxDecoration(color: Color(0xFFB8A4FF), shape: BoxShape.circle), child: const Center(child: Text('B', style: TextStyle(color: Color(0xFF241B3C), fontWeight: FontWeight.w900, fontSize: 18)))),
            const SizedBox(width: 10),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('BYTE’S STORY', style: TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: Color(0xFFBDAAFF))),
              Text('Watch it happen', style: TextStyle(fontSize: 12, color: Colors.white70)),
            ])),
            Text('${_activeBeat + 1} / ${widget.beats.length}', style: const TextStyle(color: Colors.white54)),
          ]),
        ),
        AspectRatio(
          aspectRatio: 1.48,
          child: Stack(fit: StackFit.expand, children: [
            Lottie.asset(
              'assets/animations/${widget.lessonId}.json',
              controller: _controller,
              fit: BoxFit.contain,
              repeat: false,
              onLoaded: (composition) {
                if (_controller.duration != composition.duration) _controller.duration = composition.duration;
                if (_playing && !_hasNarration && !_controller.isAnimating) _controller.repeat();
              },
              errorBuilder: (_, __, ___) => _FallbackScene(beat: beat, progress: _controller.value),
            ),
            Positioned(left: 14, right: 14, bottom: 12, child: _BeatPill(label: beat.sceneLabel)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Column(key: ValueKey(_activeBeat), crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(beat.heading, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 5),
                Text(beat.caption, style: const TextStyle(fontSize: 13, height: 1.45, color: Color(0xFFE0D9F5))),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              IconButton.filledTonal(onPressed: _toggle, icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded)),\n              if (_hasNarration) const Padding(padding: EdgeInsets.only(left: 5), child: Text('BYTE VOICE', style: TextStyle(fontSize: 9, letterSpacing: 1, color: Color(0xFFBDAAFF), fontWeight: FontWeight.w900))),
              const SizedBox(width: 10),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: (_activeBeat + 1) / widget.beats.length, minHeight: 5, backgroundColor: Colors.white12, color: const Color(0xFF8FE0D0)))),
              const SizedBox(width: 10),
              IconButton(onPressed: () { _controller.forward(from: 0); setState(() => _activeBeat = 0); }, icon: const Icon(Icons.replay_rounded, color: Colors.white70)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class StoryBeat {
  final String sceneLabel, heading, caption;
  const StoryBeat(this.sceneLabel, this.heading, this.caption);
}

class _BeatPill extends StatelessWidget {
  final String label;
  const _BeatPill({required this.label});
  @override Widget build(BuildContext context) => Align(alignment: Alignment.center, child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
    decoration: BoxDecoration(color: const Color(0xDD211C35), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
    child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900, color: Color(0xFFE9DFFF))),
  ));
}

class _FallbackScene extends StatelessWidget {
  final StoryBeat beat;
  final double progress;
  const _FallbackScene({required this.beat, required this.progress});
  @override Widget build(BuildContext context) => CustomPaint(painter: _StoryFallbackPainter(progress: progress));
}

class _StoryFallbackPainter extends CustomPainter {
  final double progress;
  const _StoryFallbackPainter({required this.progress});
  @override void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    final w = size.width, h = size.height;
    p.color = const Color(0xFF29233E); canvas.drawRect(Offset.zero & size, p);
    p.color = const Color(0xFF403451); canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0,h*.69,w,h*.31), const Radius.circular(18)),p);
    void person(double x, Color shirt, bool byte) {
      final bob = math.sin(progress * math.pi * 2 + x) * 4;
      p.color = const Color(0xFFFFD7B4); canvas.drawCircle(Offset(x,h*.37+bob), h*.105,p);
      p.color = shirt; canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x-h*.11,h*.48+bob,h*.22,h*.23), const Radius.circular(22)),p);
      p.color = const Color(0xFF29233E);
      canvas.drawCircle(Offset(x-h*.035,h*.36+bob), 2.5,p); canvas.drawCircle(Offset(x+h*.035,h*.36+bob), 2.5,p);
      p.style=PaintingStyle.stroke; p.strokeWidth=2; canvas.drawArc(Rect.fromCenter(center: Offset(x,h*.40+bob),width:12,height:7),0,math.pi,false,p); p.style=PaintingStyle.fill;
      if(byte){ p.color=const Color(0xFFFFC96D); canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x-h*.13,h*.245+bob,h*.26,h*.045),const Radius.circular(5)),p);}
    }
    person(w*.23,const Color(0xFFE98272),false);
    person(w*.72,const Color(0xFF69CDBB),true);
    p.color=const Color(0xFFFFC96D);
    final packetX=w*(.32+(.36*progress));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(packetX,h*.53),width:34,height:25),const Radius.circular(6)),p);
    p.color=const Color(0xFF302542); p.strokeWidth=2; canvas.drawLine(Offset(packetX-8,h*.53),Offset(packetX+8,h*.53),p);
  }
  @override bool shouldRepaint(covariant _StoryFallbackPainter old) => old.progress != progress;
}
