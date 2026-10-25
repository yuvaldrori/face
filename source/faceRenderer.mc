//
// FaceRenderer.mc
// Stateless drawing primitives and UI rendering logic
//

import Toybox.Graphics;
import Toybox.Lang;

module FaceRenderer {

    //
    // Render text with pre-calculated character X positions and cached dimensions
    //
    function drawCachedTightText(dc as $.Toybox.Graphics.Dc, font as $.Toybox.Graphics.FontDefinition or $.Toybox.Graphics.VectorFont, charStrings as $.Toybox.Lang.Array<$.Toybox.Lang.String>, charX as $.Toybox.Lang.Array<$.Toybox.Lang.Number>, widths as $.Toybox.Lang.Array<$.Toybox.Lang.Number>, fontH as $.Toybox.Lang.Number) as Void {
        dc.setColor($.FaceLogic.COLOR_WHITE, $.Toybox.Graphics.COLOR_TRANSPARENT);

        for (var i = 0; i < charStrings.size(); i++) {
            if ($.DEBUG_ALIGNMENT) {
                dc.setColor($.FaceLogic.COLOR_GREEN, $.Toybox.Graphics.COLOR_TRANSPARENT);
                dc.drawRectangle(charX[i], $.LayoutGenerated.Y_TIME, widths[i], fontH);
                dc.setColor($.FaceLogic.COLOR_WHITE, $.Toybox.Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(charX[i], $.LayoutGenerated.Y_TIME, font, charStrings[i], $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    //
    // Draw a ring arc based on ratio within the bottom arc bounds
    //
    function drawRingArc(dc as $.Toybox.Graphics.Dc, radius as $.Toybox.Lang.Number, ratio as $.Toybox.Lang.Float, color as $.Toybox.Graphics.ColorValue) as Void {
        if (ratio <= 0) { return; }
        var activeRatio = (ratio > 1.0) ? 1.0 : ratio;
        dc.setColor(color, $.FaceLogic.COLOR_BLACK);
        dc.setPenWidth($.LayoutGenerated.RING_WIDTH);
        var currentEnd = $.LayoutGenerated.ARC_START + ($.LayoutGenerated.ARC_SPAN * activeRatio);

        dc.drawArc($.LayoutGenerated.CX, $.LayoutGenerated.CY, radius, $.Toybox.Graphics.ARC_COUNTER_CLOCKWISE, $.LayoutGenerated.ARC_START, currentEnd.toNumber());
    }

    //
    // Draw the heart icon (lobes + bottom polygon)
    //
    function drawHeartIcon(dc as $.Toybox.Graphics.Dc, color as $.Toybox.Graphics.ColorValue) as Void {
        dc.setColor(color, $.FaceLogic.COLOR_BLACK);
        var r = $.LayoutGenerated.HEART_LOBE_R;
        dc.fillCircle($.LayoutGenerated.HEART_LOBE_L_X, $.LayoutGenerated.HEART_LOBE_Y, r);
        dc.fillCircle($.LayoutGenerated.HEART_LOBE_R_X, $.LayoutGenerated.HEART_LOBE_Y, r);

        dc.fillPolygon($.LayoutGenerated.HEART_POLY);
    }

}
