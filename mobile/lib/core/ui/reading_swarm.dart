import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// While the AI reads a file: a crowd of named pointers — each coming in a
/// ripple and going in sparks, handing its unfinished line to another,
/// now and then blinking across instead of flying, a comet tail behind it —
/// drawing the document's frame — the outer box,
/// the heading band, row and column lines, a box for each word — each
/// pointer tracing its own piece in its own colour, then the next. When the
/// page is done it fades and a new one is started. Only to look at: it
/// knows nothing of the reading's real progress. Still (one finished page)
/// when the device asks for less motion.
class ReadingSwarm extends StatefulWidget {
  const ReadingSwarm({super.key, this.height = 260, this.cursors = 16, this.seed = 7});

  final double height;
  final int cursors;
  final int seed;

  @override
  State<ReadingSwarm> createState() => _ReadingSwarmState();
}

/// One piece of the frame: a polyline a pointer traces, and how much of it
/// is drawn.
class _Shape {
  _Shape(this.points, {this.fill = false}) {
    for (var i = 1; i < points.length; i++) {
      length += (points[i] - points[i - 1]).distance;
    }
  }

  final List<Offset> points;
  final bool fill;
  double length = 0;
  double drawn = 0;
  bool taken = false;
  Color? color;

  bool get done => drawn >= length;

  /// The point [d] along it.
  Offset at(double d) {
    var left = d.clamp(0.0, length);
    for (var i = 1; i < points.length; i++) {
      final seg = (points[i] - points[i - 1]).distance;
      if (left <= seg || i == points.length - 1) {
        return Offset.lerp(points[i - 1], points[i], seg == 0 ? 1 : (left / seg).clamp(0.0, 1.0))!;
      }
      left -= seg;
    }
    return points.last;
  }

  /// The part drawn so far.
  Path drawnPath() {
    final p = Path()..moveTo(points.first.dx, points.first.dy);
    var left = drawn.clamp(0.0, length);
    for (var i = 1; i < points.length && left > 0; i++) {
      final seg = (points[i] - points[i - 1]).distance;
      final end = left >= seg ? points[i] : Offset.lerp(points[i - 1], points[i], left / seg)!;
      p.lineTo(end.dx, end.dy);
      left -= seg;
    }
    return p;
  }
}

enum _Life { hidden, appearing, alive, vanishing }

class _Cursor {
  _Cursor(this.pos, this.color, this.name);

  Offset pos;
  Offset vel = Offset.zero;
  final Color color;
  final String name;
  _Shape? task;
  bool drawing = false;
  Offset? wanderTo;

  /// Coming and going: hidden, a ripple and a pop as it comes, sparks as it
  /// goes ([vis] 0…1 is how present it is).
  _Life life = _Life.hidden;
  double lifeT = 0;

  /// Seconds before it goes (while alive), or before it comes back (hidden).
  double wait = 0;

  /// Where it comes back: a blink straight to its work instead of a flight.
  Offset? comeBackAt;

  /// Its last positions, for the comet tail.
  final List<Offset> trail = [];

  /// Its place in the ring when a page is done.
  double ringAngle = 0;

  static const appearSecs = 0.55, vanishSecs = 0.35;

  double get vis => switch (life) {
        _Life.hidden => 0,
        _Life.appearing => (lifeT / appearSecs).clamp(0.0, 1.0),
        _Life.alive => 1,
        _Life.vanishing => 1 - (lifeT / vanishSecs).clamp(0.0, 1.0),
      };

  /// Size while coming (a little past full, then back) and going.
  double get scale {
    final v = vis;
    if (life == _Life.appearing) {
      // easeOutBack
      const c1 = 1.9, c3 = c1 + 1;
      final x = v - 1;
      return 1 + c3 * x * x * x + c1 * x * x;
    }
    if (life == _Life.vanishing) return 0.4 + 0.6 * v;
    return v;
  }

  bool get working => life == _Life.alive || life == _Life.appearing;
}

/// A ripple where a pointer came, or sparks where one went.
class _Burst {
  _Burst(this.at, this.color, {required this.ripple, this.seed = 0});

  final Offset at;
  final Color color;
  final bool ripple;
  final int seed;
  double t = 0;

  static const secs = 0.7;
  bool get over => t >= secs;
}

enum _Phase { build, hold, fade }

class _ReadingSwarmState extends State<ReadingSwarm> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final math.Random _rnd = math.Random(widget.seed);
  final List<_Cursor> _cursors = [];
  final List<_Burst> _bursts = [];
  List<_Shape> _shapes = [];
  Duration _last = Duration.zero;
  double _t = 0;
  double _phaseT = 0;
  _Phase _phase = _Phase.build;
  Size _size = Size.zero;

  static const _palette = [
    Color(0xFF2563EB), Color(0xFFDB2777), Color(0xFF059669), Color(0xFFD97706),
    Color(0xFF7C3AED), Color(0xFF0891B2), Color(0xFFDC2626), Color(0xFF65A30D),
  ];
  static const _names = ['AI', 'JAN', '品番', '数量', '単価', '金額', 'メーカー', '識別', '日付', '合計', '品名', '確認'];
  static const _drawSpeed = 340.0, _flySpeed = 900.0;
  static const _trailLength = 14;

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still && _ticker.isActive) _ticker.stop();
    if (!_still && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _start(Size size) {
    _cursors.clear();
    _bursts.clear();
    for (var i = 0; i < widget.cursors; i++) {
      _cursors.add(_Cursor(
        Offset(_rnd.nextDouble() * size.width, _rnd.nextDouble() * size.height),
        _palette[i % _palette.length],
        _names[i % _names.length],
      )..ringAngle = i * 2 * math.pi / widget.cursors);
    }
    _shapes = _layout(size);
    _phase = _Phase.build;
    _phaseT = 0;
    _comeInTurn();
    if (_still) {
      for (final s in _shapes) {
        s
          ..drawn = s.length
          ..taken = true
          ..color = _palette[_rnd.nextInt(_palette.length)];
      }
    }
  }

  /// A new page: every pointer comes, one after another, somewhere new.
  void _comeInTurn() {
    for (final (i, c) in _cursors.indexed) {
      c
        ..life = _Life.hidden
        ..lifeT = 0
        ..wait = 0.08 + i * 0.09 + _rnd.nextDouble() * 0.1
        ..task = null
        ..drawing = false
        ..comeBackAt = _anywhere()
        ..trail.clear();
    }
  }

  /// A page's frame, a little different each time: its pieces in the order
  /// they are drawn — outline, heading band, lines, then the words.
  List<_Shape> _layout(Size size) {
    List<Offset> rect(Rect r) => [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft, r.topLeft];
    final area = Rect.fromLTWH(18, 14, size.width - 36, size.height - 38);
    final shapes = <_Shape>[];
    // Title and date at the top.
    shapes.add(_Shape(rect(Rect.fromLTWH(area.left, area.top, area.width * (0.22 + _rnd.nextDouble() * 0.1), 14)), fill: true));
    shapes.add(_Shape(rect(Rect.fromLTWH(area.right - area.width * 0.16, area.top, area.width * 0.16, 14))));
    final table = Rect.fromLTRB(area.left, area.top + 26, area.right, area.bottom);
    shapes.add(_Shape(rect(table)));
    final head = Rect.fromLTWH(table.left, table.top, table.width, 18);
    shapes.add(_Shape(rect(head), fill: true));
    final rows = 5 + _rnd.nextInt(3);
    final rowH = (table.height - head.height) / rows;
    for (var r = 1; r < rows; r++) {
      final y = head.bottom + r * rowH;
      shapes.add(_Shape([Offset(table.left, y), Offset(table.right, y)]));
    }
    final weights = [2.8, 1.5, 1.0, 1.0, 1.2, 0.8];
    final sum = weights.fold<double>(0, (a, b) => a + b);
    final xs = <double>[table.left];
    for (final w in weights) {
      xs.add(xs.last + table.width * w / sum);
    }
    for (var c = 1; c < xs.length - 1; c++) {
      shapes.add(_Shape([Offset(xs[c], table.top), Offset(xs[c], table.bottom)]));
    }
    // A box round each word, row by row.
    for (var r = -1; r < rows; r++) {
      final top = r < 0 ? head.top + 5 : head.bottom + r * rowH + rowH / 2 - 4;
      for (var c = 0; c < xs.length - 1; c++) {
        final cell = xs[c + 1] - xs[c];
        final w = cell * (0.35 + _rnd.nextDouble() * 0.5);
        final left = c == 0 || c == 1 ? xs[c] + 6 : xs[c + 1] - 6 - w;
        shapes.add(_Shape(rect(Rect.fromLTWH(left, top, w, 8)), fill: r < 0 || _rnd.nextDouble() < 0.25));
      }
    }
    return shapes;
  }

  Offset _anywhere() => Offset(
        16 + _rnd.nextDouble() * math.max(1, _size.width - 32),
        12 + _rnd.nextDouble() * math.max(1, _size.height - 30),
      );

  /// Toward [target] at [speed], curving a little as it goes.
  void _fly(_Cursor c, Offset target, double speed, double dt, int i) {
    var d = target - c.pos;
    final dist = d.distance;
    if (dist < 0.5) return;
    d = d / dist;
    final bend = math.sin(_t * 2.6 + i) * 0.55;
    final dir = Offset(d.dx * math.cos(bend) - d.dy * math.sin(bend), d.dx * math.sin(bend) + d.dy * math.cos(bend));
    final want = dir * math.min(speed, dist * 6);
    c.vel += (want - c.vel) * math.min(1.0, dt * 7);
    c.pos += c.vel * dt;
  }

  /// It goes, in sparks; its unfinished line is left for another to finish.
  void _vanish(_Cursor c, {Offset? comeBackAt, double away = 0}) {
    c.task?.taken = false;
    c
      ..task = null
      ..drawing = false
      ..life = _Life.vanishing
      ..lifeT = 0
      ..comeBackAt = comeBackAt
      ..wait = away;
    _bursts.add(_Burst(c.pos, c.color, ripple: false, seed: _rnd.nextInt(1 << 20)));
  }

  void _appear(_Cursor c) {
    c
      ..pos = c.comeBackAt ?? _anywhere()
      ..vel = Offset.zero
      ..comeBackAt = null
      ..life = _Life.appearing
      ..lifeT = 0
      ..wait = 3.5 + _rnd.nextDouble() * 5.5
      ..trail.clear();
    _bursts.add(_Burst(c.pos, c.color, ripple: true));
  }

  int get _present => _cursors.where((c) => c.life != _Life.hidden).length;

  void _live(_Cursor c, double dt) {
    c.lifeT += dt;
    switch (c.life) {
      case _Life.hidden:
        c.wait -= dt;
        if (c.wait <= 0 && _phase == _Phase.build) _appear(c);
      case _Life.appearing when c.lifeT >= _Cursor.appearSecs:
        c
          ..life = _Life.alive
          ..lifeT = 0;
      case _Life.vanishing when c.lifeT >= _Cursor.vanishSecs:
        c
          ..life = _Life.hidden
          ..lifeT = 0;
        if (c.comeBackAt == null) c.wait = c.wait > 0 ? c.wait : 0.4 + _rnd.nextDouble() * 1.2;
      case _Life.alive when _phase == _Phase.build:
        c.wait -= dt;
        // Its turn over: it goes (even mid-line — another takes the line
        // up), while most of the crowd stays.
        if (c.wait <= 0 && _present > widget.cursors * 0.65) {
          _vanish(c, away: 0.4 + _rnd.nextDouble() * 1.4);
        } else if (c.wait <= 0) {
          c.wait = 1 + _rnd.nextDouble() * 2;
        }
      default:
        break;
    }
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    if (_size.isEmpty) return;
    _t += dt;
    _phaseT += dt;
    for (final b in _bursts) {
      b.t += dt;
    }
    _bursts.removeWhere((b) => b.over);
    var next = 0;
    final center = Offset(_size.width / 2, _size.height / 2);
    final ring = Offset(_size.width * 0.34, _size.height * 0.34);
    for (final (i, c) in _cursors.indexed) {
      _live(c, dt);
      if (c.life == _Life.hidden) continue;
      if (_phase == _Phase.build && c.working && c.task == null) {
        while (next < _shapes.length && (_shapes[next].taken || _shapes[next].done)) {
          next++;
        }
        if (next < _shapes.length) {
          final s = _shapes[next]
            ..taken = true
            ..color ??= c.color;
          c
            ..task = s
            ..drawing = false;
          // Far away: now and then it blinks there instead of flying.
          final to = s.at(s.drawn);
          if (c.life == _Life.alive && (to - c.pos).distance > _size.width * 0.4 && _rnd.nextDouble() < 0.45) {
            _vanish(c, comeBackAt: to);
            c.task = s..taken = true;
            continue;
          }
        }
      }
      final s = c.task;
      final from = c.pos;
      if (c.life == _Life.vanishing) {
        // Drifting as it goes.
        c.pos += c.vel * dt * 0.4;
      } else if (_phase != _Phase.build) {
        // The page done: a slow ring round the middle, then out.
        final a = c.ringAngle + _t * 0.7;
        final grow = _phase == _Phase.fade ? 1 + _phaseT * 1.2 : 1.0;
        _fly(c, center + Offset(math.cos(a) * ring.dx, math.sin(a) * ring.dy) * grow, _flySpeed * 0.8, dt, i);
      } else if (s != null && !c.drawing) {
        final to = s.at(s.drawn);
        _fly(c, to, _flySpeed, dt, i);
        if ((c.pos - to).distance < 6) c.drawing = true;
      } else if (s != null) {
        s.drawn += _drawSpeed * dt;
        c.pos = s.at(s.drawn);
        c.vel = Offset.zero;
        if (s.done) c.task = null;
      } else {
        // Nothing to draw: about the whole box.
        final to = c.wanderTo ??= _anywhere();
        _fly(c, to, _flySpeed * 0.6, dt, i);
        if ((c.pos - to).distance < 10) c.wanderTo = null;
      }
      // The tail follows a flight, and shortens while it draws.
      if (!c.drawing && (c.pos - from).distance > 0.6) {
        c.trail.add(c.pos);
        if (c.trail.length > _trailLength) c.trail.removeAt(0);
      } else if (c.trail.isNotEmpty) {
        c.trail.removeAt(0);
      }
    }
    switch (_phase) {
      case _Phase.build when _shapes.every((s) => s.done):
        _phase = _Phase.hold;
        _phaseT = 0;
        // Everyone to the ring, those away come back for it.
        for (final c in _cursors) {
          c.task = null;
          if (c.life == _Life.hidden) {
            c.comeBackAt = _anywhere();
            _appear(c);
          }
        }
      case _Phase.hold when _phaseT > 2.2:
        _phase = _Phase.fade;
        _phaseT = 0;
      case _Phase.fade when _phaseT > 0.35 && _cursors.any((c) => c.life == _Life.alive):
        // Out of the ring in sparks, one after another.
        for (final (i, c) in _cursors.indexed) {
          if (c.life == _Life.alive && _phaseT > 0.35 + i * 0.03) _vanish(c, away: 99);
        }
      case _Phase.fade when _phaseT > 1.1:
        _shapes = _layout(_size);
        _phase = _Phase.build;
        _phaseT = 0;
        _comeInTurn();
      default:
        break;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(builder: (context, c) {
        final size = Size(c.maxWidth, widget.height);
        if (size != _size) {
          _size = size;
          _start(size);
        }
        final secs = _t.floor();
        final fade = _phase == _Phase.fade ? (1 - _phaseT / 0.8).clamp(0.0, 1.0) : 1.0;
        return Stack(children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(
                  key: const ValueKey('reading-swarm'),
                  painter: _SwarmPainter(
                    shapes: _shapes,
                    cursors: _still ? const [] : _cursors,
                    bursts: _still ? const [] : _bursts,
                    fade: fade,
                    settled: _phase != _Phase.build,
                    ink: scheme.onSurfaceVariant,
                    // The app's own type, so the names read in Japanese too.
                    labelStyle: (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
                        .copyWith(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 4,
            child: Text(
              '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}',
              key: const ValueKey('reading-swarm-time'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ]);
      }),
    );
  }
}

class _SwarmPainter extends CustomPainter {
  _SwarmPainter({
    required this.shapes,
    required this.cursors,
    required this.bursts,
    required this.fade,
    required this.settled,
    required this.ink,
    required this.labelStyle,
  });

  final TextStyle labelStyle;

  final List<_Shape> shapes;
  final List<_Cursor> cursors;
  final List<_Burst> bursts;
  final double fade;

  /// The page is finished: its lines settle into one quiet colour.
  final bool settled;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in shapes) {
      if (s.drawn <= 0) continue;
      final color = settled ? ink : (s.color ?? ink);
      if (s.done && s.fill && s.points.length == 5) {
        canvas.drawRect(
          Rect.fromPoints(s.points[0], s.points[2]),
          Paint()..color = color.withValues(alpha: 0.16 * fade),
        );
      }
      canvas.drawPath(
        s.drawnPath(),
        Paint()
          ..color = color.withValues(alpha: (settled ? 0.55 : 0.9) * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final b in bursts) {
      _burst(canvas, b);
    }
    for (final c in cursors) {
      if (c.life == _Life.hidden) continue;
      _tail(canvas, c);
    }
    for (final c in cursors) {
      if (c.life == _Life.hidden) continue;
      _cursor(canvas, c);
    }
  }

  /// A comet tail: thin and clear at the end, fuller near the pointer.
  void _tail(Canvas canvas, _Cursor c) {
    final pts = [...c.trail, c.pos];
    if (pts.length < 3) return;
    for (var i = 1; i < pts.length; i++) {
      final k = i / (pts.length - 1);
      canvas.drawLine(
        pts[i - 1],
        pts[i],
        Paint()
          ..color = c.color.withValues(alpha: 0.42 * k * k * c.vis)
          ..strokeWidth = 0.6 + 3.2 * k
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// A ripple where a pointer comes; sparks where one goes.
  void _burst(Canvas canvas, _Burst b) {
    final e = 1 - math.pow(1 - b.t / _Burst.secs, 3).toDouble();
    final a = (1 - b.t / _Burst.secs).clamp(0.0, 1.0);
    if (b.ripple) {
      for (final (k, lag) in [(1.0, 0.0), (0.65, 0.18)]) {
        final f = ((b.t - lag) / (_Burst.secs - lag)).clamp(0.0, 1.0);
        if (f <= 0) continue;
        final r = 3 + 26 * (1 - math.pow(1 - f, 3).toDouble());
        canvas.drawCircle(
          b.at,
          r * k + 4 * (1 - k),
          Paint()
            ..color = b.color.withValues(alpha: 0.7 * (1 - f))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6 * k + 0.4,
        );
      }
      canvas.drawCircle(b.at, 5 * a, Paint()..color = b.color.withValues(alpha: 0.25 * a));
      return;
    }
    final rnd = math.Random(b.seed);
    for (var i = 0; i < 9; i++) {
      final ang = i * 2 * math.pi / 9 + rnd.nextDouble() * 0.5;
      final reach = 10 + rnd.nextDouble() * 16;
      final at = b.at + Offset(math.cos(ang), math.sin(ang)) * reach * e;
      final paint = Paint()..color = (i.isEven ? b.color : Colors.white).withValues(alpha: 0.9 * a);
      if (i % 3 == 0) {
        // A little four-pointed star.
        final r = 3.2 * a + 0.4;
        final star = Path()
          ..moveTo(at.dx, at.dy - r)
          ..lineTo(at.dx + r * 0.28, at.dy - r * 0.28)
          ..lineTo(at.dx + r, at.dy)
          ..lineTo(at.dx + r * 0.28, at.dy + r * 0.28)
          ..lineTo(at.dx, at.dy + r)
          ..lineTo(at.dx - r * 0.28, at.dy + r * 0.28)
          ..lineTo(at.dx - r, at.dy)
          ..lineTo(at.dx - r * 0.28, at.dy - r * 0.28)
          ..close();
        canvas.drawPath(star, paint..color = b.color.withValues(alpha: 0.95 * a));
      } else {
        canvas.drawCircle(at, 1.8 * a + 0.3, paint);
      }
    }
  }

  /// A pointer, tip at its position, with its name beside it.
  void _cursor(Canvas canvas, _Cursor c) {
    final vis = c.vis;
    if (vis <= 0) return;
    canvas.save();
    canvas.translate(c.pos.dx, c.pos.dy);
    canvas.scale(math.max(0.01, c.scale));
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(0, 16)
      ..lineTo(4.2, 12.2)
      ..lineTo(7.4, 18.6)
      ..lineTo(9.8, 17.4)
      ..lineTo(6.8, 11.2)
      ..lineTo(12, 11.2)
      ..close();
    canvas.drawPath(p.shift(const Offset(0.8, 1.2)), Paint()..color = Color.fromRGBO(0, 0, 0, 0.25 * vis));
    canvas.drawPath(p, Paint()..color = c.color.withValues(alpha: vis));
    canvas.drawPath(
        p,
        Paint()
          ..color = Colors.white.withValues(alpha: vis)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
    // The name follows a moment after the pointer.
    final named = c.life == _Life.appearing ? ((c.lifeT / _Cursor.appearSecs) - 0.45).clamp(0.0, 1.0) / 0.55 : vis;
    if (named > 0) {
      final label = TextPainter(
        text: TextSpan(text: c.name, style: labelStyle.copyWith(color: Colors.white.withValues(alpha: named))),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromLTWH(11, 15, label.width + 10, label.height + 4);
      canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(5)), Paint()..color = c.color.withValues(alpha: named));
      label.paint(canvas, Offset(box.left + 5, box.top + 2));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SwarmPainter old) => true;
}
