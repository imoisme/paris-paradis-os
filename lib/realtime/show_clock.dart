import 'dart:async';
import 'dart:math' as math;
import '../data/data_source.dart';
import '../models/models.dart';

enum ShowPhase { preShow, block1, interval1, block2, interval2, block3, postShow }

extension ShowPhaseX on ShowPhase {
  String get label => switch (this) {
        ShowPhase.preShow => 'Le Préambule',
        ShowPhase.block1 => 'Block I — The Recognition',
        ShowPhase.interval1 => 'Interval I',
        ShowPhase.block2 => 'Block II — The Turn',
        ShowPhase.interval2 => 'Interval II',
        ShowPhase.block3 => 'Block III — The Encore',
        ShowPhase.postShow => 'Curtain',
      };
  bool get isInterval => this == ShowPhase.interval1 || this == ShowPhase.interval2;
  bool get isBlock =>
      this == ShowPhase.block1 || this == ShowPhase.block2 || this == ShowPhase.block3;
  int get blockIndex => switch (this) {
        ShowPhase.block1 => 1,
        ShowPhase.block2 => 2,
        ShowPhase.block3 => 3,
        _ => 0,
      };
}

class RunEntry {
  final ShowNumber number;
  final int startSec; // offset from show start (21:00), including intervals
  final int endSec;
  const RunEntry(this.number, this.startSec, this.endSec);
}

class ActivityEvent {
  final String text;
  final String tag; // SHOW / CUE / F&B / SYSTEM / ALERT
  final DateTime at;
  ActivityEvent(this.text, this.tag, this.at);
}

class Incident {
  final String message;
  final InjuryStatus severity; // reuse colour scale
  final int fromSec;
  final int toSec;
  const Incident(this.message, this.severity, this.fromSec, this.toSec);
}

/// Immutable snapshot pushed to the UI every tick.
class TonightState {
  final DateTime simTime;
  final bool isShowtime;
  final int speed;
  final ShowKind show;
  final ShowPhase phase;
  final ShowNumber? currentNumber;
  final ShowNumber? nextNumber;
  final int elapsedSec; // into the show
  final int totalSec;
  final int numberElapsedSec;
  final int varianceSec; // +late / -early vs schedule
  final double liveRevenue; // tonight, AED
  final double targetRevenue;
  final double occupancy; // 0..1
  final double mtdRevenue;
  final double showHealth; // 0..1
  final int runNight; // which night of the run
  final List<(Cue, CueState)> cues;
  final String? activeIncident;
  final InjuryStatus incidentSeverity;
  final List<ActivityEvent> feed;

  const TonightState({
    required this.simTime,
    required this.isShowtime,
    required this.speed,
    required this.show,
    required this.phase,
    required this.currentNumber,
    required this.nextNumber,
    required this.elapsedSec,
    required this.totalSec,
    required this.numberElapsedSec,
    required this.varianceSec,
    required this.liveRevenue,
    required this.targetRevenue,
    required this.occupancy,
    required this.mtdRevenue,
    required this.showHealth,
    required this.runNight,
    required this.cues,
    required this.activeIncident,
    required this.incidentSeverity,
    required this.feed,
  });
}

/// The realtime engine. StreamController-driven; advances tonight's run while
/// SHOWTIME is on, ticking revenue, cues, occupancy, variance & formations.
class ShowClock {
  ShowClock(this.data) {
    _buildRunningOrder();
    _emit(); // initial pre-show snapshot
  }

  final DataSource data;
  final _ctrl = StreamController<TonightState>.broadcast();
  Stream<TonightState> get stream => _ctrl.stream;

  // Tonight = Saturday Cabaret (weekend, ~85%).
  final ShowKind _show = ShowKind.cabaret;
  static const _startHour = 21;
  static const _intervalSec = 15 * 60;
  static const _runNight = 9;

  late final List<RunEntry> _order;
  late final int _showTotalSec;
  late final double _targetRevenue;

  Timer? _timer;
  bool _showtime = false;
  int _speed = 8;
  int _elapsed = 0; // seconds into show (can be negative during pre-show)
  final List<ActivityEvent> _feed = [];
  TonightState? _last;
  TonightState? get last => _last;

  final _incidents = const [
    Incident('Table 14 below min-spend — F&B nudged to upsell', InjuryStatus.niggle, 1080, 1440),
    Incident('Quick-change tight: Andrei Volkov — 45s window', InjuryStatus.rehab, 3120, 3300),
    Incident('HOLD called then cleared — fly cue recovered', InjuryStatus.niggle, 5700, 5880),
  ];

  void _buildRunningOrder() {
    final nums = data.numbersForShow(_show);
    final order = <RunEntry>[];
    var t = 0;
    var lastBlock = 1;
    for (final n in nums) {
      if (n.block != lastBlock) {
        t += _intervalSec; // interval between blocks
        lastBlock = n.block;
      }
      order.add(RunEntry(n, t, t + n.durationSec + 12));
      t += n.durationSec + 12; // small reset gap
    }
    _order = order;
    _showTotalSec = t;
    _targetRevenue = data.finance.baseRevenueMonthly / 26; // ~per night
  }

  // ── Controls ────────────────────────────────────────────────────
  void toggleShowtime() {
    _showtime = !_showtime;
    if (_showtime) {
      if (_elapsed < 0) _elapsed = 0; // jump to curtain
      _pushFeed('SHOWTIME — house lights to half', 'SHOW');
      _timer = Timer.periodic(const Duration(milliseconds: 420), (_) => _tick());
    } else {
      _timer?.cancel();
      _pushFeed('Showtime paused', 'SYSTEM');
    }
    _emit();
  }

  void setSpeed(int s) {
    _speed = s;
    _pushFeed('Demo speed → ${s}×', 'SYSTEM');
    _emit();
  }

  void reset() {
    _timer?.cancel();
    _showtime = false;
    _elapsed = 0;
    _feed.clear();
    _emit();
  }

  void _tick() {
    _elapsed += _speed;
    if (_elapsed >= _showTotalSec + 120) {
      _showtime = false;
      _timer?.cancel();
      _pushFeed('Curtain. Post-show summary ready.', 'SHOW');
    }
    _emit();
  }

  // ── Derivation ──────────────────────────────────────────────────
  ShowPhase _phaseFor(int e) {
    if (e < 0) return ShowPhase.preShow;
    if (e >= _showTotalSec) return ShowPhase.postShow;
    // find block boundaries from order
    final b1 = _order.where((o) => o.number.block == 1);
    final b2 = _order.where((o) => o.number.block == 2);
    final b3 = _order.where((o) => o.number.block == 3);
    if (e < b1.last.endSec) return ShowPhase.block1;
    if (e < b2.first.startSec) return ShowPhase.interval1;
    if (e < b2.last.endSec) return ShowPhase.block2;
    if (e < b3.first.startSec) return ShowPhase.interval2;
    return ShowPhase.block3;
  }

  RunEntry? _entryAt(int e) {
    for (final o in _order) {
      if (e >= o.startSec && e < o.endSec) return o;
    }
    return null;
  }

  RunEntry? _nextEntry(int e) {
    for (final o in _order) {
      if (o.startSec > e) return o;
    }
    return null;
  }

  int _varianceFor(ShowPhase phase, int e) {
    // scripted drift: peaks +90s in block 2, recovers in block 3
    final base = switch (phase) {
      ShowPhase.block1 => 12,
      ShowPhase.interval1 => 30,
      ShowPhase.block2 => 90,
      ShowPhase.interval2 => 60,
      ShowPhase.block3 => 42,
      _ => 0,
    };
    final wobble = (math.sin(e / 40) * 8).round();
    return base + wobble;
  }

  void _pushFeed(String text, String tag) {
    _feed.insert(0, ActivityEvent(text, tag, _simTime()));
    if (_feed.length > 16) _feed.removeLast();
  }

  DateTime _simTime() {
    final base = DateTime(2026, 6, 6, _startHour, 0); // Saturday 21:00
    return base.add(Duration(seconds: _elapsed));
  }

  void _emit() {
    final e = _elapsed;
    final phase = _phaseFor(e);
    final entry = _entryAt(e);
    final next = _nextEntry(e);
    final current = (phase.isBlock) ? entry?.number : null;

    // cue states for current number
    final cues = <(Cue, CueState)>[];
    if (current != null && entry != null) {
      final into = e - entry.startSec;
      for (final c in current.cues) {
        final st = into < c.atSec
            ? CueState.standby
            : (into < c.atSec + 2.0 ? CueState.go : CueState.done);
        cues.add((c, st));
      }
    }

    // revenue: lerp toward target across the show, plus jitter
    final prog = (e / _showTotalSec).clamp(0.0, 1.0);
    final occ = 0.70 + 0.15 * math.min(1, prog * 1.6) + math.sin(e / 90) * 0.01;
    final occClamped = occ.clamp(0.0, 0.92);
    final preSeat = _targetRevenue * 0.12;
    final live = _showtime || e > 0
        ? preSeat + (_targetRevenue * occClamped / 0.85 - preSeat) * prog
        : preSeat;

    // incident active?
    String? inc;
    var sev = InjuryStatus.fit;
    for (final i in _incidents) {
      if (e >= i.fromSec && e < i.toSec) {
        inc = i.message;
        sev = i.severity;
      }
    }

    final variance = (phase.isBlock || phase.isInterval) ? _varianceFor(phase, e) : 0;
    final health = (1.0 - (variance.abs() / 600) - (inc != null ? 0.08 : 0)).clamp(0.0, 1.0);

    // MTD: 8 prior nights banked + tonight
    final mtd = _targetRevenue * (_runNight - 1) * 0.96 + live;

    // feed on number change
    final prevId = _last?.currentNumber?.id;
    if (current != null && current.id != prevId) {
      _pushFeed('${current.title} — ${current.type.label}, ${current.castIds.length} on', 'SHOW');
    }
    if (phase.isInterval && _last?.phase.isInterval == false) {
      _pushFeed('${phase.label} — bars open', 'F&B');
    }

    final state = TonightState(
      simTime: _simTime(),
      isShowtime: _showtime,
      speed: _speed,
      show: _show,
      phase: phase,
      currentNumber: current,
      nextNumber: next?.number,
      elapsedSec: e.clamp(0, _showTotalSec),
      totalSec: _showTotalSec,
      numberElapsedSec: entry != null ? (e - entry.startSec).clamp(0, 99999) : 0,
      varianceSec: variance,
      liveRevenue: live,
      targetRevenue: _targetRevenue,
      occupancy: occClamped.toDouble(),
      mtdRevenue: mtd,
      showHealth: health,
      runNight: _runNight,
      cues: cues,
      activeIncident: inc,
      incidentSeverity: sev,
      feed: List.unmodifiable(_feed),
    );
    _last = state;
    if (!_ctrl.isClosed) _ctrl.add(state);
  }

  // Exposed for modules that need the static running order.
  List<RunEntry> get runningOrder => _order;
  int get showTotalSec => _showTotalSec;
  double get targetRevenue => _targetRevenue;

  void dispose() {
    _timer?.cancel();
    _ctrl.close();
  }
}
