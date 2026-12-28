part of '../widgets.dart';

class LifespanBarGroup extends StatelessWidget {
  const LifespanBarGroup({required this.statuses, super.key});

  final List<LifespanStatus> statuses;

  static String _detail(LifespanStatus s) {
    String km = integerFormat.format(s.remainingKm.abs());
    String interval = integerFormat.format(s.intervalKm);
    return '${s.remainingKm < 0 ? 'Pasado por' : 'Faltan'} $km km · '
        'cada $interval km';
  }

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final LifespanStatus s in statuses) ...<Widget>[
        LifespanBar(
          label: lifespanCategoryLabel(s.category),
          progress: s.progress,
          detail: _detail(s),
        ),
        const SizedBox(height: 16),
      ],
    ],
  );
}
