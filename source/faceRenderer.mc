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
    // Draw a full 360-degree progress ring clockwise from ARC_START (12 o'clock)
    //
    function drawRingArc(dc as Graphics.Dc, radius as Number, ratio as Float, color as Graphics.ColorValue) as Void {
        var sweepDeg = FaceLogic.getArcSweepDegrees(ratio);
        if (sweepDeg <= 0) { return; }

        dc.setColor(color, FaceLogic.COLOR_BLACK);
        dc.setPenWidth(LayoutGenerated.RING_WIDTH);

        if (sweepDeg >= LayoutGenerated.ARC_SPAN) {
            dc.drawCircle(LayoutGenerated.CX, LayoutGenerated.CY, radius);
            return;
        }

        var endDeg = (LayoutGenerated.ARC_START - sweepDeg + LayoutGenerated.ARC_SPAN) % LayoutGenerated.ARC_SPAN;
        dc.drawArc(LayoutGenerated.CX, LayoutGenerated.CY, radius, Graphics.ARC_CLOCKWISE, LayoutGenerated.ARC_START, endDeg);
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

    //
    // Draw the vertical battery glyph (white outline + top nub, precomputed colored fill from bottom up)
    //
    function drawBatteryIcon(dc as Graphics.Dc, fillH as Number, fillColor as Graphics.ColorValue) as Void {
        dc.setColor(FaceLogic.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(LayoutGenerated.BATT_OUTLINE_W);
        dc.fillRectangle(
            LayoutGenerated.BATT_NUB_X,
            LayoutGenerated.BATT_NUB_Y,
            LayoutGenerated.BATT_NUB_W,
            LayoutGenerated.BATT_NUB_H
        );
        dc.drawRectangle(
            LayoutGenerated.BATT_BODY_X,
            LayoutGenerated.BATT_BODY_Y,
            LayoutGenerated.BATT_BODY_W,
            LayoutGenerated.BATT_BODY_H
        );

        if (fillH > 0) {
            dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(
                LayoutGenerated.BATT_FILL_X,
                LayoutGenerated.BATT_FILL_BOTTOM - fillH,
                LayoutGenerated.BATT_FILL_W,
                fillH
            );
        }
    }

}
