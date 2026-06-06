import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/ship_component_model.dart';
import '../../providers/game_providers.dart';

/// Scrollable inventory of equippable components.
class ComponentInventoryPanel extends ConsumerWidget {
  const ComponentInventoryPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);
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
              'Component Inventory',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (selectedSlot == null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Select a grid slot to equip a component',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange,
                      ),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: inventory.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final component = catalog[inventory[index]]!;
                  return _InventoryTile(
                    component: component,
                    enabled: selectedSlot != null,
                    onEquip: () {
                      if (selectedSlot != null) {
                        controller.equipComponent(selectedSlot, component.id);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryTile extends StatelessWidget {
  const _InventoryTile({
    required this.component,
    required this.enabled,
    required this.onEquip,
  });

  final ShipComponentModel component;
  final bool enabled;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final typeLabel = component.type.name[0].toUpperCase() +
        component.type.name.substring(1);

    return ListTile(
      enabled: enabled,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: enabled
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.grey.withValues(alpha: 0.05),
      leading: CircleAvatar(
        backgroundColor: _rarityColor(component.rarity).withValues(alpha: 0.2),
        child: Icon(_typeIcon(component.type), size: 18),
      ),
      title: Text(component.name, style: const TextStyle(fontSize: 13)),
      subtitle: Text(
        '$typeLabel · ${component.weight}t · ${component.energyDraw}e',
        style: const TextStyle(fontSize: 11),
      ),
      trailing: enabled
          ? IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: onEquip,
            )
          : null,
      onTap: enabled ? onEquip : null,
    );
  }

  Color _rarityColor(ComponentRarity rarity) => switch (rarity) {
        ComponentRarity.common => Colors.grey,
        ComponentRarity.uncommon => Colors.green,
        ComponentRarity.rare => Colors.blue,
        ComponentRarity.epic => Colors.purple,
        ComponentRarity.legendary => Colors.orange,
      };

  IconData _typeIcon(ShipComponentType type) => switch (type) {
        ShipComponentType.weapon => Icons.whatshot,
        ShipComponentType.shield => Icons.shield,
        ShipComponentType.engine => Icons.rocket_launch,
        ShipComponentType.utility => Icons.build,
      };
}
