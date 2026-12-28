part of '../widgets.dart';

/// Selector del ícono de la app. No se muestra donde no se puede cambiar
/// (ej. web).
class AppIconSelector extends ConsumerWidget {
  const AppIconSelector({super.key});
  static const Logger _log = Logger('AppIconSelector');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AppIcon? current = ref.watch(appIconControllerProvider).value;
    if (current == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Ícono de la app', style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              for (AppIcon icon in AppIcon.values)
                _AppIconOption(
                  icon: icon,
                  selected: icon == current,
                  onTap: () => _select(context, ref, icon),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    AppIcon icon,
  ) async {
    try {
      await ref.read(appIconControllerProvider.notifier).select(icon);
    } catch (e) {
      _log.error('_select(${icon.name}): $e');
      if (context.mounted) {
        showErrorSnackBar(context, 'No se pudo cambiar el ícono.');
      }
    }
  }
}

class _AppIconOption extends StatelessWidget {
  const _AppIconOption({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final AppIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: selected
                    ? BlueprintColors.accentOrange
                    : BlueprintColors.outlineVariant,
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset(icon.asset, width: 64, height: 64),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            icon.label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: selected ? BlueprintColors.accentOrange : null,
            ),
          ),
        ],
      ),
    ),
  );
}
