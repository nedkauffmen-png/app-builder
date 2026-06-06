import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/game_seed_data.dart';
import '../../models/ship_component_model.dart';
import '../../providers/game_providers.dart';
import '../../services/ship_builder_service.dart';

/// Visual grid architecture for modular ship assembly.
class ShipGridWidget extends ConsumerWidget {
  const ShipGridWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blueprint = ref.watch(shipBuilderControllerProvider);
    final catalog = ref.watch(componentCatalogProvider);
    final selectedSlot = ref.watch(selectedSlotProvider);
    final controller = ref.read(shipBuilderControllerProvider.notifier);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              blueprint.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${blueprint.gridRows}×${blueprint.gridCols} Modular Grid',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: blueprint.gridCols / blueprint.gridRows,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: blueprint.gridCols,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                ),
                itemCount: blueprint.gridRows * blueprint.gridCols,
                itemBuilder: (context, index) {
                  final row = index ~/ blueprint.gridCols;
                  final col = index % blueprint.gridCols;
                  final slotKey = ShipBuilderService.slotKey(row, col);
                  final componentId = blueprint.gridLayout[slotKey];
                  final component =
                      componentId != null ? catalog[componentId] : null;
                  final isSelected = selectedSlot == slotKey;

                  return _GridSlot(
                    component: component,
                    isSelected: isSelected,
                    onTap: () => controller.selectSlot(slotKey),
                    onLongPress: component != null
                        ? () => controller.unequipComponent(slotKey)
                        : null,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap a slot to select · Long-press to unequip',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridSlot extends StatelessWidget {
  const _GridSlot({
    required this.component,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });

  final ShipComponentModel? component;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final typeColor = component != null
        ? _typeColor(component!.type)
        : Colors.grey.shade800;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: component != null
              ? typeColor.withValues(alpha: 0.25)
              : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : typeColor.withValues(alpha: 0.5),
            width: isSelected ? 2.5 : 1,
          ),
        ),
        child: component != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_typeIcon(component!.type), color: typeColor, size: 18),
                  const SizedBox(height: 2),
                  Text(
                    component!.name.split(' ').first,
                    style: TextStyle(fontSize: 8, color: typeColor),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              )
            : Icon(Icons.add, color: Colors.grey.shade600, size: 16),
      ),
    );
  }

  Color _typeColor(ShipComponentType type) => switch (type) {
        ShipComponentType.weapon => const Color(0xFFEF5350),
        ShipComponentType.shield => const Color(0xFF42A5F5),
        ShipComponentType.engine => const Color(0xFF66BB6A),
        ShipComponentType.utility => const Color(0xFFFFA726),
      };

  IconData _typeIcon(ShipComponentType type) => switch (type) {
        ShipComponentType.weapon => Icons.whatshot,
        ShipComponentType.shield => Icons.shield,
        ShipComponentType.engine => Icons.rocket_launch,
        ShipComponentType.utility => Icons.build,
      };
}
