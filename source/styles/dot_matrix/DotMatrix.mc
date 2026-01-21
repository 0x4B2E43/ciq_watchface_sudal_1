import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class DotMatrix {
    // This class is now a lightweight state holder.
    // All heavy lifting (JSON loading, drawing) has been moved to ThemeRenderer 
    // or replaced with Font-based rendering.

    var _dotSize as Number = 6;
    var _spacing as Number = 2;
    var _color as Number = Graphics.COLOR_GREEN;
    var _shape as Number = 0; // 0: Circle, 1: Square

    function initialize(dotSize as Number, spacing as Number, color as Number) {
        _dotSize = dotSize;
        _spacing = spacing;
        _color = color;
    }

    function setColor(color as Number) as Void {
        _color = color;
    }

    function setSize(dotSize as Number, spacing as Number) as Void {
        _dotSize = dotSize;
        _spacing = spacing;
    }

    function setShape(shape as Number) as Void {
        _shape = shape;
    }
}
