import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_providers.dart';
import 'widgets/component_inventory_panel.dart';
import 'widgets/resource_bar.dart';
import 'widgets/ship_grid_widget.dart';
import 'widgets/ship_stat_card.dart';

/// Modular ship assembly screen with live stat recalculation.
class ShipYardScreen extends ConsumerWidget {
  const ShipYardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blueprint = ref.watch(shipBuilderControllerProvider);
    final stats = ref.watch(computedShipStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ship Yard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showHelpDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ResourceBar(),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;

                if (isWide) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              const Expanded(child: ShipGridWidget()),
                              const SizedBox(height: 16),
                              ShipStatCard(stats: stats, blueprint: blueprint),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          flex: 2,
                          child: ComponentInventoryPanel(),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const ShipGridWidget(),
                      const SizedBox(height: 16),
                      ShipStatCard(stats: stats, blueprint: blueprint),
                      const SizedBox(height: 16),
                      const SizedBox(
                        height: 320,
                        child: ComponentInventoryPanel(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ship Yard'),
        content: const Text(
          'Tap a grid slot to select it, then choose a component from '
          'inventory to equip. Stats update live as you modify the layout. '
          'Long-press a fitted component to remove it.\n\n'
          'Equipping costs alloy and energy from your resource pool.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
