part of '../widgets.dart';

String _revisionPriceLabel(ServiceRevision revision) =>
    switch (revision.price) {
      null => 'Por confirmar',
      0 => 'Sin costo',
      int price => copFormat.format(price),
    };

/// Próxima revisión del concesionario (cuánto falta y cuánto cuesta) y, al
/// desplegarla, el plan completo con precios. [onRegister] abre el
/// formulario con los datos de la revisión.
class ServicePlanCard extends StatefulWidget {
  const ServicePlanCard({
    required this.progress,
    required this.onRegister,
    super.key,
  });

  final ServicePlanProgress progress;
  final ValueChanged<ServiceRevision> onRegister;

  @override
  State<ServicePlanCard> createState() => _ServicePlanCardState();
}

class _ServicePlanCardState extends State<ServicePlanCard> {
  /// A partir de cuántos km restantes se resalta la próxima revisión.
  static const int _soonKm = 1000;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    ServiceRevision? next = widget.progress.next;
    return DashboardSectionCard(
      title: 'PRÓXIMA REVISIÓN',
      icon: Icons.event_repeat_outlined,
      actionLabel: _expanded ? 'OCULTAR PLAN' : 'VER PLAN',
      onAction: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (next == null)
            const Text(
              'Completaste todas las revisiones del plan.',
              style: AppTextStyles.bodyMedium,
            )
          else
            ..._nextRevision(next),
          if (_expanded) ...<Widget>[
            const SizedBox(height: 16),
            for (final ServiceRevisionStatus s in widget.progress.revisions)
              _RevisionRow(
                status: s,
                onRegister: s.state == ServiceRevisionState.skipped
                    ? () => widget.onRegister(s.revision)
                    : null,
              ),
            const SizedBox(height: 12),
            const Text(
              'Precios de referencia de Metrokia, IVA incluido '
              '(dic. 2026). Confírmalos al agendar.',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _nextRevision(ServiceRevision next) {
    int remaining = next.km - widget.progress.currentOdometer;
    Color color = remaining < 0
        ? BlueprintColors.danger
        : remaining <= _soonKm
        ? BlueprintColors.warning
        : BlueprintColors.successGreen;
    String distance = integerFormat.format(remaining.abs());
    return <Widget>[
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: <Widget>[
          Text(
            '${integerFormat.format(next.km)} km',
            style: AppTextStyles.titleLarge,
          ),
          Text(_revisionPriceLabel(next), style: AppTextStyles.titleMedium),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        remaining < 0
            ? 'Pasada por $distance km'
            : remaining == 0
            ? 'Te toca ahora'
            : 'Faltan $distance km',
        style: AppTextStyles.bodyMedium.copyWith(color: color),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => widget.onRegister(next),
        icon: const Icon(Icons.check),
        label: const Text('Ya la hice, registrar'),
      ),
    ];
  }
}

class _RevisionRow extends StatelessWidget {
  const _RevisionRow({required this.status, this.onRegister});

  final ServiceRevisionStatus status;
  final VoidCallback? onRegister;

  @override
  Widget build(BuildContext context) {
    MaintenanceRecord? record = status.record;
    (IconData, Color, String?) look = switch (status.state) {
      ServiceRevisionState.done => (
        Icons.check_circle_outline,
        BlueprintColors.successGreen,
        record == null ? 'Hecha' : 'Hecha el ${formatShortDate(record.date)}',
      ),
      ServiceRevisionState.skipped => (
        Icons.help_outline,
        BlueprintColors.textMuted,
        'Sin registro',
      ),
      ServiceRevisionState.next => (
        Icons.arrow_circle_right_outlined,
        BlueprintColors.accentOrange,
        'Próxima',
      ),
      ServiceRevisionState.upcoming => (
        Icons.circle_outlined,
        BlueprintColors.textMuted,
        null,
      ),
    };
    var (IconData icon, Color color, String? detail) = look;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: BlueprintColors.outlineVariant)),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${integerFormat.format(status.revision.km)} km',
                  style: AppTextStyles.bodyMedium,
                ),
                if (detail != null)
                  Text(
                    detail,
                    style: AppTextStyles.bodySmall.copyWith(color: color),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (onRegister != null)
            TextButton(onPressed: onRegister, child: const Text('Registrar'))
          else
            Text(
              // Hecha: lo que se pagó de verdad, no el precio de lista.
              record == null
                  ? _revisionPriceLabel(status.revision)
                  : record.totalCost == 0
                  ? 'Sin costo'
                  : copFormat.format(record.totalCost),
              style: AppTextStyles.bodyMedium,
            ),
        ],
      ),
    );
  }
}
