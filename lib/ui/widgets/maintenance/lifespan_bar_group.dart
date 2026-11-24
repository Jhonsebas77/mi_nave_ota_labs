part of '../widgets.dart';

class LifespanBarGroup extends StatelessWidget {
  const LifespanBarGroup({required this.statuses, super.key});

  final List<LifespanStatus> statuses;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final LifespanStatus s in statuses) ...<Widget>[
        LifespanBar(
          label: lifespanCategoryLabel(s.category),
          progress: s.progress,
        ),
        const SizedBox(height: 16),
      ],
    ],
  );
}
