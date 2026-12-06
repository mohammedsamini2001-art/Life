# HIKMAH WORLDS - Technical Architecture

## 1. Architecture objectives

- Android-first execution.
- PC portability in future.
- Offline-first gameplay.
- Modular gameplay systems.
- Low-memory and low-storage awareness.
- Separation between game logic and cloud services.
- Secure and validated AI-generated content.

## 2. Technology stack

| Layer | Technology |
|---|---|
| Game engine | Godot 4.x |
| Gameplay scripting | GDScript |
| Native extensions | C++ / GDExtension |
| AI service | Python / FastAPI |
| Cloud database | PostgreSQL, when required |
| Local game persistence | Godot save data |
| Source control | Git |
| Repository hosting | GitHub |
| Asset storage | Cloud object storage, when required |

## 3. Game client modules

### Player
- Third-person movement.
- Camera control.
- Player interaction.
- Player statistics.

### World
- Environment management.
- District loading.
- Lighting.
- Day and night cycle.
- Weather.
- Navigation.

### NPC
- Character definitions.
- Local behaviour.
- Navigation.
- Dialogue.
- Interaction states.

### Missions
- Mission definitions.
- Objectives.
- Mission progression.
- Rewards.
- Branching decisions.
- Mission validation.

### Vehicles
- Vehicle movement.
- Driving physics.
- Vehicle interaction.
- Vehicle entry and exit.

### Inventory
- Items.
- Equipment.
- Player resources.
- Inventory persistence.

### Save system
- Player position.
- Player statistics.
- Mission state.
- World decisions.
- Inventory.
- Save version and validation.

### User interface
- Main menu.
- Mobile controls.
- Dialogue interface.
- Mission objectives.
- Settings.
- Save/load interface.

## 4. Offline-first design

Core gameplay must not require internet connectivity.

The local game client owns:
- Player movement.
- NPC behaviour.
- Vehicle physics.
- Mission execution.
- Dialogue playback.
- Inventory.
- Save and load.

Cloud services are optional additions.

## 5. AI story architecture

The AI story service must never directly execute arbitrary gameplay actions.

Proposed flow:

1. Receive a structured story request.
2. Load relevant world and character context.
3. Generate a mission or dialogue proposal.
4. Validate the response against game rules.
5. Check available gameplay objectives.
6. Approve or reject the proposal.
7. Deliver approved content to the game.
8. Cache content locally where appropriate.

AI-generated missions must use supported gameplay objectives.

The game must continue functioning when the AI service is unavailable.

## 6. Backend architecture

Future backend responsibilities:

- Optional user accounts.
- Cloud save synchronization.
- AI story generation.
- Content distribution.
- Game analytics, subject to privacy controls.

The backend is not required for the first playable prototype.

## 7. Performance strategy

Initial target hardware includes entry-level Android devices.

Strategies:
- Compatibility renderer.
- Low-poly environments.
- Compressed textures.
- Limited NPC populations.
- Visibility culling.
- Level-of-detail models.
- Baked lighting where practical.
- Small playable districts.
- Adjustable graphics settings.

Actual performance targets will be established through device testing.

## 8. Platform portability

Android is the primary platform.

PC support should remain possible through:
- Platform-independent gameplay logic.
- Configurable input systems.
- Resolution-independent UI.
- Separated rendering and gameplay responsibilities.
- Avoidance of Android-only assumptions in shared systems.

## 9. Security

- Never embed AI provider secrets in the game client.
- Validate all cloud responses.
- Treat AI-generated content as untrusted input.
- Validate save data.
- Use HTTPS for future online services.

## 10. Architecture status

This document defines the proposed architecture.

No gameplay systems, backend services or AI integrations
are claimed to be implemented yet.
