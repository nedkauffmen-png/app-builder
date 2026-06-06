# Galaxy Fleet Executive

Mobile strategy game featuring modular ship building and asynchronous galaxy sector warfare.

## Architecture

Clean separation across layers:

```
lib/
├── models/          # Immutable data models (Equatable, JSON serializable)
├── services/        # Pure business logic controllers
├── providers/       # Riverpod state management wiring
├── screens/         # UI views only — no business logic
│   └── widgets/     # Reusable screen components
├── data/            # Seed catalogs and static content
└── theme/           # App theming
```

## Systems

### Modular Ship Building
- `ShipComponentModel` — weapon, shield, engine, utility parts
- `ShipBlueprintModel` — hull grid layout with computed stats
- `ShipBuilderService` — dynamic weight, speed, fuel calculations
- `ShipYardScreen` — grid UI, inventory panel, live stat card

### Asynchronous Sector Warfare
- `SectorModel` — map nodes with faction influence tracking
- `SectorControlService` — async battle tick resolution, repair cycles
- `GalaxyMapScreen` — tactical node map with deploy fleet actions

### Resource Integration
- `PlayerResourceModel` — credits, fuel, alloy, energy, influence
- `ServerTimeService` — server-authoritative timestamps for travel and repair
- All deployment and repair durations use server time, not client clock

## Getting Started

```bash
cd galaxy_fleet_executive
flutter pub get
flutter run
```

## Running Tests

```bash
flutter test
```

## Key Design Decisions

1. **Repair Cycle over destruction** — defeated ships enter a timed repair state
2. **Server-authoritative time** — `ServerTimeService.now` drives all durations
3. **Live stat recalculation** — `computedShipStatsProvider` reacts to grid changes
4. **Type-safe enums** — component types, ship status, deployment status
