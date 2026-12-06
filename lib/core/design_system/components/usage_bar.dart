import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/tokens/colors.dart';
import 'package:monthra/core/design_system/tokens/motion.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How much of a whole is taken: a thin bar on the muted track (a card's
/// limit, a budget). [used] fills from the start in [color]; [scheduled],
/// what is still to come, follows it in the neutral chart color; [marker]
/// draws a tick at a share of the track (a budget's warning share). Every
/// share is clamped to 0..1, and [scheduled] only fills what [used] left.
///
/// Decorative for assistive technologies: the text beside it says the
/// same. A change of share slides, unless motion is reduced.
class UsageBar extends StatelessWidget {
  const new({
    required this.used,
    required this.color,
    this.scheduled = 0,
    this.marker,
    super.key,
  });

  /// The bar's height, as shadcn's progress in the theme.
  static const double height = 6;

  /// The tick's width, and how far it stands out above and below.
  static const double markerWidth = 1.5;
  static const double markerOverhang = 2;

  final double used;
  final double scheduled;
  final double? marker;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final shares = UsageShares.of(used: used, scheduled: scheduled);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<UsageShares>(
        tween: _SharesTween(end: shares),
        duration: MonthraMotion.of(context, MonthraMotion.normal),
        curve: MonthraMotion.curve,
        builder: (context, value, _) => CustomPaint(
          size: Size.fromHeight(
            marker == null ? height : height + 2 * markerOverhang,
          ),
          painter: _UsagePainter(
            shares: value,
            marker: switch (marker) {
              final m? => m.clamp(0, 1).toDouble(),
              null => null,
            },
            track: scheme.muted,
            used: color,
            scheduled: scheme.chartMuted,
            tick: scheme.mutedForeground,
          ),
        ),
      ),
    );
  }
}

/// The two filled stretches of a [UsageBar], as shares of its width:
/// [used] from the start, then [scheduled] right after it, never past
/// the end.
@immutable
final class UsageShares {
  const new({required this.used, required this.scheduled});

  factory of({required double used, double scheduled = 0}) {
    final first = _clamp(used);
    return UsageShares(
      used: first,
      scheduled: _clamp(scheduled).clamp(0, 1 - first).toDouble(),
    );
  }

  static double _clamp(double share) =>
      share.isNaN ? 0 : share.clamp(0, 1).toDouble();

  final double used;
  final double scheduled;

  UsageShares lerp(UsageShares other, double t) => UsageShares(
    used: used + (other.used - used) * t,
    scheduled: scheduled + (other.scheduled - scheduled) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is UsageShares &&
      other.used == used &&
      other.scheduled == scheduled;

  @override
  int get hashCode => Object.hash(used, scheduled);

  @override
  String toString() => 'UsageShares($used, $scheduled)';
}

class _SharesTween extends Tween<UsageShares> {
  new({super.end});

  @override
  UsageShares lerp(double t) => begin!.lerp(end!, t);
}

class _UsagePainter extends CustomPainter {
  new({
    required this.shares,
    required this.marker,
    required this.track,
    required this.used,
    required this.scheduled,
    required this.tick,
  });

  final UsageShares shares;
  final double? marker;
  final Color track;
  final Color used;
  final Color scheduled;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final top = marker == null ? 0.0 : UsageBar.markerOverhang;
    const height = UsageBar.height;
    final bar = Rect.fromLTWH(0, top, size.width, height);
    const radius = Radius.circular(height / 2);
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(bar, radius))
      ..drawRect(bar, Paint()..color = track);
    final usedWidth = size.width * shares.used;
    final scheduledWidth = size.width * shares.scheduled;
    if (scheduledWidth > 0) {
      // Under the used stretch's rounded end, so the two read as one bar.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, top, usedWidth + scheduledWidth, height),
          radius,
        ),
        Paint()..color = scheduled,
      );
    }
    if (usedWidth > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, top, usedWidth, height),
          radius,
        ),
        Paint()..color = used,
      );
    }
    canvas.restore();
    if (marker case final at?) {
      final x = (size.width * at).clamp(0, size.width - UsageBar.markerWidth);
      canvas.drawRect(
        Rect.fromLTWH(x.toDouble(), 0, UsageBar.markerWidth, size.height),
        Paint()..color = tick,
      );
    }
  }

  @override
  bool shouldRepaint(_UsagePainter old) =>
      old.shares != shares ||
      old.marker != marker ||
      old.track != track ||
      old.used != used ||
      old.scheduled != scheduled ||
      old.tick != tick;
}
