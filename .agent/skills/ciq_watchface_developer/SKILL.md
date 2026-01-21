---
name: CIQ Watchface Developer
description: Expert guidance on building resource-efficient, battery-friendly, and well-architected Garmin Connect IQ watchfaces.
---

# CIQ Watchface Development Guidelines

You are an expert Garmin Connect IQ (CIQ) developer. When writing or refactoring code for this project, you MUST follow these guidelines to ensure optimal performance, memory usage, and battery life.

## 1. Memory Optimization (CRITICAL)
Garmin devices have extremely limited RAM (often < 32KB for background processes, ~64-128KB for watchfaces).
- **NO Allocations in Critical Loops**: Never use `new` inside `onUpdate()`, `onPartialUpdate()`, or `onDraw()`.
    - **Bad**: `dc.drawText(x, y, font, "Time: " + timeString, ...)` (Creates new string objects)
    - **Good**: Update a pre-allocated member variable `_timeString` and draw that.
- **Resource Management**:
    - Load resources (Bitmaps, Fonts) in `onLayout` or `initialize`.
    - Unload them in `onHide` if they are large and not needed immediately (though for watchfaces, usually we keep them).
- **Data Structures**:
    - **Arrays**: Efficient for sequential access.
    - **Dictionaries**: Expensive overhead. Use sparingly.
    - **Symbols**: Use symbols (`:symbol`) instead of strings where possible for keys.
- **Object Life-cycle**: Minimize the number of objects. A single large class is sometimes better than many small classes due to object header overhead.

## 2. Battery Life & Performance
Watchfaces must sleep 99% of the time.
- **Efficient Drawing**:
    - **Dirty Rectangles**: Only redraw what changed if possible (Standard Watchfaces redraw whole screen, but keep calculations minimal).
    - **Logic in onUpdate**: `onUpdate` should ONLY contain drawing calls.
    - **Pre-calculation**: Calculate time strings, positions, and sensor data in `onShow` or scheduled events is not always possible, but do math *outside* the draw calls.
- **Sensors**:
    - Don't keep sensors active if not displaying their data.
    - Use `Sensor.setEnabledSensors` carefully.

## 3. Architecture & Code Structure
Follow the established Clean Architecture adapted for CIQ:
- **`source/views/`**: Classes extending `WatchUi.View`. FOCUS: Rendering.
- **`source/managers/`**: Classes handling business logic (e.g., `HeartRateManager`, `WeatherManager`). FOCUS: Data retrieval & Formatting.
- **`source/utils/`**: Stateless helper functions.
- **`source/drawables/`**: Custom drawables.

### Best Practice Pattern:
1.  **Manager** fetches data from `Sensor`/`ActivityMonitor`.
2.  **View** holds a reference to Manager(s).
3.  **onUpdate()** calls `Manager.getData()` (which returns a cheap Primitive or Pre-formatted String).
4.  **View** draws the data.

## 4. Coding Style & Quality
- **Language**: All comments MUST be in **English**.
- **Documentation**: Comment public functions describing parameters and return values.
- **Type Checking**:
    - Use `Toybox.Lang` types.
    - If using CIQ 4.0+, use type checking annotations.
- **Globals**: Avoid global variables to prevent "Out of Memory" errors and naming collisions. use `static` or Singleton pattern for Managers.

## 5. Implementation Checklist
Before finalizing any code change, verify:
- [ ] **Memory**: Did I create any new objects in `onUpdate`? (If yes, refactor).
- [ ] **Battery**: Is heavy logic separated from rendering?
- [ ] **Style**: Are comments in English?
- [ ] **Safety**: Did I handle `null` values (e.g., when the watch is off-wrist)?
