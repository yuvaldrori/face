//
// faceRenderer.mc
// Stateless drawing primitives and UI rendering logic
//

import Toybox.Graphics;
import Toybox.Lang;

module FaceRenderer {

    //
    // Render text with pre-calculated character X positions
    //
    function drawCachedTightText(dc as Graphics.Dc, font as Graphics.FontDefinition or Graphics.VectorFont, charStrings as Array<String>, charX as Array<Number>) as Void {
        dc.setColor(FaceLogic.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        for (var i = 0; i < charStrings.size(); i++) {
            dc.drawText(charX[i], LayoutGenerated.Y_TIME, font, charStrings[i], Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    //
    // Draw a ring arc mapped across its visible span below RING_CLIP_Y
    //
    function drawRingArc(dc as Graphics.Dc, radius as Number, ratio as Float, color as Graphics.ColorValue, visStart as Number, visSpan as Number) as Void {
        if (ratio <= 0.0) { return; }

        var endDeg = (ratio >= 1.0)
            ? LayoutGenerated.ARC_END
            : (visStart + (visSpan * ratio)).toNumber();
        if (endDeg <= LayoutGenerated.ARC_START) { return; }

        dc.setColor(color, FaceLogic.COLOR_BLACK);
        dc.setPenWidth(LayoutGenerated.RING_WIDTH);
        dc.drawArc(LayoutGenerated.CX, LayoutGenerated.CY, radius, Graphics.ARC_COUNTER_CLOCKWISE, LayoutGenerated.ARC_START, endDeg);
    }

    //
    // Draw the heart icon (lobes + bottom polygon)
    //
    function drawHeartIcon(dc as Graphics.Dc, color as Graphics.ColorValue) as Void {
        dc.setColor(color, FaceLogic.COLOR_BLACK);
        var r = LayoutGenerated.HEART_LOBE_R;
        dc.fillCircle(LayoutGenerated.HEART_LOBE_L_X, LayoutGenerated.HEART_LOBE_Y, r);
        dc.fillCircle(LayoutGenerated.HEART_LOBE_R_X, LayoutGenerated.HEART_LOBE_Y, r);

        dc.fillPolygon(LayoutGenerated.HEART_POLY);
    }

}
