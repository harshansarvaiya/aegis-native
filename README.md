# AEGIS Native — Standalone Windows `.exe` (Godot 4.3 Forward+ Vulkan)

Native Windows executable build of **AEGIS** derived from [Mnilax/aegis](https://github.com/Mnilax/aegis) (credits in [CREDITS.md](CREDITS.md) and [LICENSE](LICENSE)). **Compiled automatically in GitHub Actions so no engine, IDE, or SDK installation is required on your Windows laptop.**

---

## Quick Download & Play (Office / Windows Laptop)

1. Open the **[Releases page](https://github.com/harshansarvaiya/aegis-native/releases)** and download **`AEGIS-Windows.zip`**.
2. Extract anywhere on your PC.
3. Double-click **`AEGIS.exe`**.
   - *(If your company laptop GPU restricts Vulkan, run **`Launch_SafeMode_OpenGL.bat`** instead — it launches cleanly with OpenGL Compatibility mode.)*

---

## Features & Controls

- **Vulkan PBR & Reflections**: Wet rain-slick asphalt reflecting street lights and glowing repulsors (SSR + SSAO + Volumetric Fog + ACES Bloom + 4K shadows; toggle **`F4`** for SDFGI real-time Global Illumination if on a dedicated GPU, **`N`** for Sunset/Daylight).
- **Playable Tony Stark (`Y`) & Suit Fly-Back**:
  - Press **`Y`** inside the armor: camera orbits smoothly to 3/4 view, all 16 Titan GLB plates hinge open, and Tony steps out onto the street.
  - Controls in Human mode: GTA San Andreas-inspired directional turning (`W/A/S/D`), jog/sprint (`Shift`), jump vault & landing crouch (`Space`), brawler punches (`J`), dodge (`L`), realistic fall damage.
  - Press **`Y`** again (even mid-freefall off a skyscraper!): the empty armor ignites its thrusters, rockets back across the city, arrests your fall, and wraps plates cleanly around Tony.
- **Iron Man Flight & Destruction**:
  - **`F`**: Flight mode toggle (**`Space`** / **`C`** lift/descend, **`Shift`** supersonic boost)
  - **`LMB` / `RMB`**: Repulsor bolts / Continuous plasma beam
  - **`Q`**: Area shockwave (shatters nearby skyscraper stacks into falling `RigidBody3D` debris)
- **Interactive Physics-Ragdoll NPCs**:
  - Pedestrians feature distinct traits (smartphone filmers, timid crouch-cowerers, social/curious watchers) and dynamically burst/tumble in real multi-limb `RigidBody3D` physics on fatal impacts or falling masonry, while survivors limp away and witnesses panic.
- **`Esc`**: Unlock/relock mouse cursor · **`R`**: Reset city & encounter.
