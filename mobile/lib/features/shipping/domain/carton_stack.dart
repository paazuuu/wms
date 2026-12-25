// How high the cartons of a pallet stand: the very sums of the 3D page
// (web/stack3d/stack.js), so that the height said here is the one seen there.
// Changed there, it is to be changed here: tools/stack3d/heights.json holds
// what both must come to.

import 'dart:math';
import 'dart:typed_data';

const _eps = 0.05;

/// A carton on a pallet, in cm from the pallet's corner; [r]: turned a
/// quarter.
class StackBox {
  StackBox(this.l, this.w, this.h, this.kg, {this.x = 0, this.y = 0, this.z = 0, this.r = 0});

  final double l, w, h, kg;
  double x, y, z;
  int r;

  double get len => r == 0 ? l : w;
  double get wid => r == 0 ? w : l;
  double get top => z + h;

  /// Longer or wider than the pallet, whichever way it is turned.
  bool tooBig(double L, double W) => !(l <= L + _eps && w <= W + _eps) && !(w <= L + _eps && l <= W + _eps);
}

double _cross(double a0, double a1, double b0, double b1) => max(0, min(a1, b1) - max(a0, b0));

bool _over(StackBox a, StackBox b) =>
    _cross(a.x, a.x + a.len, b.x, b.x + b.len) > _eps && _cross(a.y, a.y + a.wid, b.y, b.y + b.wid) > _eps;

double _restZ(StackBox b, List<StackBox> others) {
  var z = 0.0;
  for (final o in others) {
    if (!identical(o, b) && o.top > z && _over(b, o)) z = o.top;
  }
  return z;
}

/// The cartons that would tip, with what stands on them.
int _tipping(List<StackBox> boxes) {
  final kg = List.filled(boxes.length, 0.0), mx = List.filled(boxes.length, 0.0), my = List.filled(boxes.length, 0.0);
  void add(int i, double k, double x, double y) {
    kg[i] += k;
    mx[i] += k * x;
    my[i] += k * y;
  }

  var bad = 0;
  final order = [for (var i = 0; i < boxes.length; i++) i]..sort((a, c) => boxes[a].z == boxes[c].z ? a - c : boxes[c].z.compareTo(boxes[a].z));
  for (final i in order) {
    final b = boxes[i];
    add(i, max(0.1, b.kg), b.x + b.len / 2, b.y + b.wid / 2);
    if (b.z < _eps) continue;
    var area = 0.0, x0 = double.infinity, x1 = -double.infinity, y0 = double.infinity, y1 = -double.infinity;
    final on = <(int, double, double, double)>[];
    for (var j = 0; j < boxes.length; j++) {
      final o = boxes[j];
      if (j == i || (o.top - b.z).abs() >= _eps || !_over(b, o)) continue;
      final a0 = max(b.x, o.x), a1 = min(b.x + b.len, o.x + o.len), b0 = max(b.y, o.y), b1 = min(b.y + b.wid, o.y + o.wid);
      final a = (a1 - a0) * (b1 - b0);
      area += a;
      on.add((j, a, (a0 + a1) / 2, (b0 + b1) / 2));
      (x0, x1, y0, y1) = (min(x0, a0), max(x1, a1), min(y0, b0), max(y1, b1));
    }
    final cx = mx[i] / kg[i], cy = my[i] / kg[i], dx = b.len * 0.15, dy = b.wid * 0.15;
    if (!(area / (b.l * b.w) >= 0.6 && x0 < cx - dx && x1 > cx + dx && y0 < cy - dy && y1 > cy + dy)) bad++;
    for (final (j, a, x, y) in on) {
      add(j, kg[i] * a / area, x, y);
    }
  }
  return bad;
}

// What a place costs beside its height, as in stack.js.
const _bare = 400.0, _corner = 25.0, _tips = 80.0, _weak = 40.0, _alone = 30.0;

/// A pallet being filled, as plain rows of numbers.
class _Pile {
  _Pile(this.L, this.W, int n, {this.lean = true})
      : x0 = Float64List(n),
        x1 = Float64List(n),
        y0 = Float64List(n),
        y1 = Float64List(n),
        top = Float64List(n),
        hs = Float64List(n),
        kgs = Float64List(n);

  final double L, W;

  /// Seeking the sides of its neighbours, or not (stack.js).
  final bool lean;
  final Float64List x0, x1, y0, y1, top, hs, kgs;
  final high = <int>[];
  final xs = <double>[0], ys = <double>[0];
  int n = 0, tried = 0;

  double get height => high.isEmpty ? 0 : top[high.first];

  void add(double x, double y, double z, double l, double w, double h, double kg) {
    final i = n++, t = z + h;
    x0[i] = x;
    x1[i] = x + l;
    y0[i] = y;
    y1[i] = y + w;
    top[i] = t;
    hs[i] = h;
    kgs[i] = kg;
    var k = 0;
    while (k < high.length && top[high[k]] > t) {
      k++;
    }
    high.insert(k, i);
    _edge(xs, x);
    _edge(xs, x + l);
    _edge(ys, y);
    _edge(ys, y + w);
  }

  static void _edge(List<double> at, double v) {
    final r = (v * 10 + 0.5).floorToDouble() / 10;
    var k = 0;
    while (k < at.length && at[k] < r) {
      k++;
    }
    if (k == at.length || at[k] != r) at.insert(k, r);
  }

  /// The best place for one of l × w × h and kg: low, with something as heavy
  /// under all of it, against the others. risk: what is not so there.
  (double x, double y, double z, int r, double risk) place(double l0, double w0, double h, double kg) {
    var cost = double.infinity, bx = 0.0, by = 0.0, bz = 0.0, risk = 0.0;
    var br = 0;
    final turns = (l0 - w0).abs() < _eps ? 1 : 2;
    for (var r = 0; r < turns; r++) {
      final l = r == 0 ? l0 : w0, w = r == 0 ? w0 : l0;
      final wide = l > L + _eps || w > W + _eps;
      final ax = wide ? [(L - l) / 2] : xs, ay = wide ? [(W - w) / 2] : ys;
      for (final x in ax) {
        if (!wide && x + l > L + _eps) break;
        for (final y in ay) {
          if (!wide && y + w > W + _eps) break;
          tried++;
          var z = 0.0;
          for (final i in high) {
            if (min(x + l, x1[i]) - max(x, x0[i]) > _eps && min(y + w, y1[i]) - max(y, y0[i]) > _eps) {
              z = top[i];
              break;
            }
          }
          final low = z + h + (x + y) * 0.01;
          var c = low;
          if (c >= cost - 1e-9) continue;
          if (z >= _eps) {
            final ex = l * 0.08, ey = w * 0.08;
            var light = 0.0, c00 = false, c10 = false, c01 = false, c11 = false;
            var area = 0.0, a0 = double.infinity, a1 = -double.infinity, b0 = double.infinity, b1 = -double.infinity;
            for (final i in high) {
              if (top[i] < z - _eps) break;
              if (top[i] > z + _eps) continue;
              final u0 = max(x, x0[i]), u1 = min(x + l, x1[i]), v0 = max(y, y0[i]), v1 = min(y + w, y1[i]);
              if (u1 - u0 <= _eps || v1 - v0 <= _eps) continue;
              final a = (u1 - u0) * (v1 - v0);
              area += a;
              if (kgs[i] < kg * 0.8) light += a * (1 - kgs[i] / kg);
              final west = u0 <= x + ex, east = u1 >= x + l - ex, north = v0 <= y + ey, south = v1 >= y + w - ey;
              if (west && north) c00 = true;
              if (east && north) c10 = true;
              if (west && south) c01 = true;
              if (east && south) c11 = true;
              (a0, a1, b0, b1) = (min(a0, u0), max(a1, u1), min(b0, v0), max(b1, v1));
            }
            final s = min(1.0, area / (l * w)), cx = x + l / 2, cy = y + w / 2;
            if (s < 0.98) c += (0.98 - s) * _bare;
            final bare = (c00 ? 0 : 1) + (c10 ? 0 : 1) + (c01 ? 0 : 1) + (c11 ? 0 : 1);
            c += light / (l * w) * _weak + bare * _corner;
            if (!(s >= 0.6 && a0 < cx - l * 0.15 && a1 > cx + l * 0.15 && b0 < cy - w * 0.15 && b1 > cy + w * 0.15)) c += _tips;
          }
          if (c >= cost - 1e-9) continue;
          var beside = 0.0;
          for (var i = 0; i < n; i++) {
            final dz = min(z + h, top[i]) - max(z, top[i] - hs[i]);
            if (dz <= _eps) continue;
            final dx = min(x + l, x1[i]) - max(x, x0[i]), dy = min(y + w, y1[i]) - max(y, y0[i]);
            if (dy > _eps && ((x1[i] - x).abs() < 1 || (x0[i] - x - l).abs() < 1)) beside += dy * dz;
            if (dx > _eps && ((y1[i] - y).abs() < 1 || (y0[i] - y - w).abs() < 1)) beside += dx * dz;
          }
          final alone = _alone * (1 - beside / (2 * (l + w) * h)), k = c - low + alone;
          if (lean) c += alone;
          if (c < cost - 1e-9) (cost, bx, by, bz, br, risk) = (c, x, y, z, r, k);
        }
      }
    }
    return (bx, by, bz, br, risk);
  }
}

void _placeOne(StackBox b, List<StackBox> others, double L, double W) {
  final pile = _Pile(L, W, others.length);
  for (final o in others) {
    pile.add(o.x, o.y, o.z, o.len, o.wid, o.h, o.kg);
  }
  final (x, y, z, r, _) = pile.place(b.l, b.w, b.h, b.kg);
  b
    ..x = x
    ..y = y
    ..z = z
    ..r = r;
}

int _by(double a, double b) => b.compareTo(a);
int _first(int a, int Function() b) => a != 0 ? a : b();
int _bigger(StackBox a, StackBox b) =>
    _first(_by(a.l, b.l), () => _first(_by(a.w, b.w), () => _first(_by(a.h, b.h), () => _by(a.kg, b.kg))));
double _m3(StackBox b) => b.l * b.w * b.h;

/// How high (cm, without the pallet) [boxes] stand, stacked anew.
double arrangeHeight(List<StackBox> boxes, double L, double W, {int tries = 400, int work = 300000}) {
  if (boxes.isEmpty) return 0;
  final orders = <int Function(StackBox, StackBox)>[
    (a, b) => _first(_by(a.h, b.h), () => _first(_by(a.l * a.w, b.l * b.w), () => _bigger(a, b))),
    (a, b) => _first(_by(_m3(a), _m3(b)), () => _bigger(a, b)),
    (a, b) => _first(_by(a.l * a.w, b.l * b.w), () => _first(_by(a.h, b.h), () => _bigger(a, b))),
    (a, b) => _first(_by(a.kg, b.kg), () => _bigger(a, b)),
    (a, b) => _first(_by(a.kg / _m3(a), b.kg / _m3(b)), () => _bigger(a, b)),
  ];
  final sum = boxes.fold(0.0, (a, b) => a + b.kg), all = sum == 0 ? 1.0 : sum;
  var best = double.infinity, height = 0.0, looked = 0;
  var bestOrder = boxes, bestLean = true;
  void attempt(List<StackBox> order, bool lean) {
    final pile = _Pile(L, W, order.length, lean: lean);
    final put = <StackBox>[];
    var middle = 0.0, risk = 0.0;
    for (final b in order) {
      final (x, y, z, r, k) = pile.place(b.l, b.w, b.h, b.kg);
      put.add(StackBox(b.l, b.w, b.h, b.kg, x: x, y: y, z: z, r: r));
      pile.add(x, y, z, put.last.len, put.last.wid, b.h, b.kg);
      middle += b.kg * (z + b.h / 2) / all;
      risk += k * 0.1;
      if (pile.height + middle + risk >= best) break;
    }
    looked += pile.tried;
    var cost = pile.height + middle + risk;
    if (cost >= best - 1e-6) return;
    cost += _tipping(put) * 25;
    if (cost < best - 1e-6) (best, height, bestOrder, bestLean) = (cost, pile.height, order, lean);
  }

  for (final by in orders) {
    for (final lean in const [true, false]) {
      attempt([...boxes]..sort(by), lean);
    }
  }
  final kinds = {for (final b in boxes) (b.l, b.w, b.h)}.length;
  var n = 11;
  int rnd(int to) => (n = (n * 48271) % 2147483647) % to;
  for (var i = 0; kinds > 1 && i < tries && looked < work; i++) {
    final order = [...bestOrder];
    for (var k = rnd(3) + 1; k > 0; k--) {
      final b = order.removeAt(rnd(order.length));
      order.insert(rnd(order.length + 1), b);
    }
    attempt(order, i % 4 != 0 ? bestLean : !bestLean);
  }
  return height;
}

/// How high [boxes] stand where they were left; [added]: those new to the
/// pallet, found a place among them. None left: all stacked anew.
double restoreHeight(List<StackBox> kept, List<StackBox> added, double L, double W) {
  if (kept.isEmpty) return arrangeHeight(added, L, W);
  for (final b in kept) {
    b.x = b.len >= L ? (L - b.len) / 2 : min(max(b.x, 0), L - b.len);
    b.y = b.wid >= W ? (W - b.wid) / 2 : min(max(b.y, 0), W - b.wid);
  }
  final on = <StackBox>[];
  final low = [for (var i = 0; i < kept.length; i++) (i, kept[i])]
    ..sort((a, b) => a.$2.z == b.$2.z ? a.$1 - b.$1 : a.$2.z.compareTo(b.$2.z));
  for (final (_, b) in low) {
    b.z = _restZ(b, on);
    on.add(b);
  }
  for (final b in [...added]..sort((a, b) => _first(_by(a.l * a.w, b.l * b.w), () => _bigger(a, b)))) {
    _placeOne(b, on, L, W);
    on.add(b);
  }
  return on.fold(0.0, (a, b) => max(a, b.top));
}
