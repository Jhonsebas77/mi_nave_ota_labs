part of '../widgets.dart';

/// Total pagado en mantenimientos y datos del último servicio. Espera
/// [records] no vacío y ordenado del más reciente al más antiguo.
class MaintenanceKpis extends StatelessWidget {
  const MaintenanceKpis({required this.records, super.key});

  final List<MaintenanceRecord> records;

  @override
  Widget build(BuildContext context) {
    double total = records.fold(
      0,
      (double sum, MaintenanceRecord r) => sum + r.totalCost,
    );
    MaintenanceRecord last = records.first;
    // IntrinsicHeight + stretch: ver KpiCardsRow.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: KpiCard(
              icon: Icons.payments_outlined,
              label: 'Total gastado',
              value: copFormat.format(total),
              subtitle: records.length == 1
                  ? 'En 1 servicio'
                  : 'En ${records.length} servicios',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KpiCard(
              icon: Icons.history,
              label: 'Último servicio',
              value: integerFormat.format(last.odometer),
              unit: 'km',
              subtitle: formatShortDate(last.date),
            ),
          ),
        ],
      ),
    );
  }
}
