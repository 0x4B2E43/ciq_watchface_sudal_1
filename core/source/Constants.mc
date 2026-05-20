// ============================================
// Constants - Centralized Constant Definitions
// ============================================
// Compile-time constants have zero runtime cost

module Core {
    // Data Field Types
    module DataFieldType {
        const BATTERY = 0;
        const STEPS = 1;
        const CALORIES = 2;
        const HEART_RATE = 3;
        const NONE = 4;
        const PRESSURE = 5;
        // 6 is skipped (legacy)
        const PULSE_OX = 7;
        const BODY_BATTERY = 8;
        const VO2_MAX = 9;
        // 10 (HRV) removed: SensorHistory HRV was never wired up (always read 0)
        const STRESS = 11;
        const FLOORS = 12;
    }

    // Secondary Display Options
    module SecondaryDisplay {
        const SECONDS = 0;
        const AMPM = 1;
        const YEAR = 2;
        const NONE = 3;
    }

    // Bottom Bar Data Types
    module BottomBarType {
        const BATTERY = 0;
        const STEPS = 1;
        const FLOORS = 2;
        const CALORIES = 3;
        const ACTIVE_MINUTES = 4;
    }

    // Dot Shapes
    module DotShape {
        const CIRCLE = 0;
        const SQUARE = 1;
    }

    // Battery Display Modes
    module BatteryMode {
        const PERCENTAGE = 0;
        const DAYS = 1;
    }

    // UI Colors (Compile-time)
    module Colors {
        const INACTIVE = 0x303030;
        const TRACK = 0x444444;
        const LABEL = 0x888888;
        
        // Morandi Palette
        const WHITE = 0xFFFFFF;
        const HAZE_BLUE = 0x6A8493;
        const SAGE_GREEN = 0x8FA691;
        const DUSTY_ROSE = 0xBC8F8F;
        const OCHRE = 0xD4C4A8;
        const LAVENDER = 0xB6A6CA;
        const WARM_GREY = 0xA9A9A9;
    }

    // Data Field Position (4 anchors above the time: H1/H2/M1/M2)
    module Position {
        const TOP_LEFT = 0;
        const MID_LEFT = 1;
        const TOP_RIGHT = 2;
        const MID_RIGHT = 3;
    }
}
