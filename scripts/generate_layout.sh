#!/bin/bash
set -euo pipefail

# Garmin Connect IQ Layout Generator for Fenix 8 47mm Solar (MIP)
WIDTH=${1:-260}
HEIGHT=${2:-260}
MC_OUT="source/layoutGenerated.mc"
TMP_OUT=$(mktemp)
trap 'rm -f "$TMP_OUT"' EXIT

awk -v W="$WIDTH" -v H="$HEIGHT" '
BEGIN {
    cx = int(W / 2)
    cy = int(H / 2)
    screen_r = int(W / 2) - 1

    # --- Ring Configuration (Full 360° Steps ring flush to outer edge, starting at 12:00) ---
    ring_width = 12
    ring_steps_r = screen_r - int(ring_width / 2)
    steps_inner_r = ring_steps_r - int(ring_width / 2)

    arc_start = 90
    arc_span = 360

    # --- Huge Vector Font Positioning (shifted up 6px for 2-line weather breathing room) ---
    huge_font_h = 180
    huge_ink_top = 33
    huge_ink_h = 111
    time_tracking = -14
    time_y_offset = -6
    centered_time_ink_top = cy - int(huge_ink_h / 2)
    time_ink_top = centered_time_ink_top + time_y_offset
    time_ink_bottom = time_ink_top + huge_ink_h - 1
    y_time = time_ink_top - huge_ink_top

    # --- HR & Weather Vertical Positioning (HR pinned inside top ring; weather tracks shifted clock) ---
    small_font_h = 32
    small_ink_top = 6
    small_ink_h = 19
    hr_centered_gap = 15
    hr_ink_bottom = centered_time_ink_top - hr_centered_gap - 1
    hr_ink_top = hr_ink_bottom - (small_ink_h - 1)
    y_hr = hr_ink_top - small_ink_top
    weather_1line_gap = 15
    temp_ink_top = time_ink_bottom + weather_1line_gap + 1
    temp_ink_bottom = temp_ink_top + small_ink_h - 1
    y_weather = temp_ink_top - small_ink_top

    weather_ring_pad = 4
    weather_safe_r = steps_inner_r - weather_ring_pad
    weather_dy = temp_ink_bottom - cy
    weather_max_half_w = int(sqrt(weather_safe_r * weather_safe_r - weather_dy * weather_dy))
    weather_max_w = 2 * weather_max_half_w

    weather_2line_top_gap = 6
    weather_2line_gap = 3
    weather_l1_ink_top = time_ink_bottom + weather_2line_top_gap + 1
    weather_l1_ink_bottom = weather_l1_ink_top + small_ink_h - 1
    y_weather_line1 = weather_l1_ink_top - small_ink_top

    weather_l2_ink_top = weather_l1_ink_bottom + weather_2line_gap + 1
    weather_l2_ink_bottom = weather_l2_ink_top + small_ink_h - 1
    y_weather_line2 = weather_l2_ink_top - small_ink_top

    weather_l1_dy = weather_l1_ink_bottom - cy
    weather_l1_max_w = 2 * int(sqrt(weather_safe_r * weather_safe_r - weather_l1_dy * weather_l1_dy))

    weather_bezel_pad = 2
    weather_bezel_safe_r = screen_r - weather_bezel_pad
    weather_l1_bezel_max_w = 2 * int(sqrt(weather_bezel_safe_r * weather_bezel_safe_r - weather_l1_dy * weather_l1_dy))

    weather_l2_dy = weather_l2_ink_bottom - cy
    weather_l2_max_w = 2 * int(sqrt(weather_safe_r * weather_safe_r - weather_l2_dy * weather_l2_dy))
    weather_l2_bezel_max_w = 2 * int(sqrt(weather_bezel_safe_r * weather_bezel_safe_r - weather_l2_dy * weather_l2_dy))

    # --- Heart Icon, HR (Left) & Battery Glyph + Days (Right) Horizontal Layout ---
    heart_lobe_r = 5
    heart_lobe_offset = 4
    heart_lobe_y_offset = -3
    heart_poly_h_offset = 9
    heart_poly_tip_v = 9
    heart_poly_top_v_offset = 1
    hr_ink_center = int((hr_ink_top + hr_ink_bottom) / 2)

    top_row_heart_y = hr_ink_center + heart_lobe_y_offset
    heart_ring_pad = 3
    heart_max_center_r = steps_inner_r - heart_ring_pad - heart_lobe_r
    heart_lobe_dy = cy - top_row_heart_y
    heart_lobe_dx = int(sqrt(heart_max_center_r * heart_max_center_r - heart_lobe_dy * heart_lobe_dy))

    hr_icon_w = 2 * (heart_lobe_offset + heart_lobe_r)
    hr_gap = 5
    hr_text_est_w = 40
    heart_lobe_l_x = cx - heart_lobe_dx
    hr_left = heart_lobe_l_x - heart_lobe_r
    hr_x = heart_lobe_l_x + heart_lobe_offset
    heart_lobe_r_x = hr_x + heart_lobe_offset
    hr_text_x = hr_left + hr_icon_w + hr_gap

    batt_outline_w = 1
    batt_fill_pad = 1
    batt_nub_w = 6
    batt_nub_h = 2
    batt_body_w = 12
    batt_body_y = hr_ink_top + batt_nub_h
    batt_body_h = small_ink_h - batt_nub_h

    batt_ring_pad = 3
    batt_safe_r = steps_inner_r - batt_ring_pad
    batt_text_dy = cy - hr_ink_top
    batt_right_dx = int(sqrt(batt_safe_r * batt_safe_r - batt_text_dy * batt_text_dy))
    batt_group_right = cx + batt_right_dx

    batt_text_est_w = 40
    batt_gap = 5
    batt_text_x = batt_group_right - batt_text_est_w
    batt_icon_right = batt_text_x - batt_gap
    batt_body_x = batt_icon_right - batt_body_w

    batt_nub_x = batt_body_x + int((batt_body_w - batt_nub_w) / 2)
    batt_nub_y = hr_ink_top
    batt_inset = batt_outline_w + batt_fill_pad
    batt_fill_x = batt_body_x + batt_inset
    batt_fill_w = batt_body_w - (2 * batt_inset)
    batt_fill_max_h = batt_body_h - (2 * batt_inset)
    batt_fill_bottom = batt_body_y + batt_body_h - batt_inset

    heart_lobe_y = top_row_heart_y

    p1_x = hr_x - heart_poly_h_offset
    p2_x = hr_x + heart_poly_h_offset
    poly_top_y = heart_lobe_y + heart_poly_top_v_offset
    p3_y = hr_ink_center + heart_poly_tip_v

    # --- Touch Targets (Generous press-and-hold hitboxes) ---
    touch_v_pad = 7
    touch_h_pad = 10

    hr_group_right = hr_text_x + hr_text_est_w
    top_touch_split = int((hr_group_right + batt_body_x) / 2)

    touch_hr_x1 = hr_left - touch_h_pad
    touch_hr_x2 = top_touch_split
    touch_hr_w = touch_hr_x2 - touch_hr_x1
    touch_hr_h = 44
    touch_hr_y1 = y_hr - touch_v_pad
    touch_hr_y2 = touch_hr_y1 + touch_hr_h

    touch_batt_x1 = top_touch_split + 1
    touch_batt_x2 = batt_group_right + touch_h_pad
    touch_batt_w = touch_batt_x2 - touch_batt_x1
    touch_batt_h = 44
    touch_batt_y1 = y_hr - touch_v_pad
    touch_batt_y2 = touch_batt_y1 + touch_batt_h

    touch_temp_w = weather_l1_bezel_max_w
    touch_temp_h = 48
    touch_temp_x1 = int(cx - (touch_temp_w / 2))
    touch_temp_x2 = int(cx + (touch_temp_w / 2))
    touch_temp_y1 = y_weather - touch_v_pad
    touch_temp_y2 = touch_temp_y1 + touch_temp_h

    printf "module LayoutGenerated {\n"
    printf "    const WIDTH = %d;\n", W
    printf "    const HEIGHT = %d;\n", H
    printf "    const CX = %d;\n", cx
    printf "    const CY = %d;\n", cy
    printf "    const SCREEN_R = %d;\n\n", screen_r

    printf "    const RING_WIDTH = %d;\n", ring_width
    printf "    const RING_STEPS_R = %d;\n\n", ring_steps_r

    printf "    const ARC_START = %d;\n", arc_start
    printf "    const ARC_SPAN = %d;\n\n", arc_span

    printf "    const Y_TIME = %d;\n", y_time
    printf "    const HUGE_FONT_SIZE = %d;\n", huge_font_h
    printf "    const TIME_TRACKING = %d;\n\n", time_tracking

    printf "    const Y_HR = %d;\n", y_hr
    printf "    const HR_LEFT = %d;\n", hr_left
    printf "    const HR_TEXT_X = %d;\n", hr_text_x
    printf "    const BATT_TEXT_X = %d;\n", batt_text_x
    printf "    const BATT_OUTLINE_W = %d;\n", batt_outline_w
    printf "    const BATT_NUB_X = %d;\n", batt_nub_x
    printf "    const BATT_NUB_Y = %d;\n", batt_nub_y
    printf "    const BATT_NUB_W = %d;\n", batt_nub_w
    printf "    const BATT_NUB_H = %d;\n", batt_nub_h
    printf "    const BATT_BODY_X = %d;\n", batt_body_x
    printf "    const BATT_BODY_Y = %d;\n", batt_body_y
    printf "    const BATT_BODY_W = %d;\n", batt_body_w
    printf "    const BATT_BODY_H = %d;\n", batt_body_h
    printf "    const BATT_FILL_X = %d;\n", batt_fill_x
    printf "    const BATT_FILL_W = %d;\n", batt_fill_w
    printf "    const BATT_FILL_MAX_H = %d;\n", batt_fill_max_h
    printf "    const BATT_FILL_BOTTOM = %d;\n", batt_fill_bottom
    printf "    const BATT_ICON_RIGHT = %d;\n", batt_icon_right
    printf "    const BATT_GROUP_RIGHT = %d;\n", batt_group_right
    printf "    const HEART_LOBE_R = %d;\n", heart_lobe_r
    printf "    const HEART_LOBE_L_X = %d;\n", heart_lobe_l_x
    printf "    const HEART_LOBE_R_X = %d;\n", heart_lobe_r_x
    printf "    const HEART_LOBE_Y = %d;\n\n", heart_lobe_y

    printf "    const HEART_POLY = [[%d, %d], [%d, %d], [%d, %d]];\n\n", p1_x, poly_top_y, p2_x, poly_top_y, hr_x, p3_y

    printf "    const Y_WEATHER = %d;\n", y_weather
    printf "    const Y_WEATHER_LINE1 = %d;\n", y_weather_line1
    printf "    const Y_WEATHER_LINE2 = %d;\n", y_weather_line2
    printf "    const WEATHER_MAX_W = %d;\n", weather_max_w
    printf "    const WEATHER_LINE1_MAX_W = %d;\n", weather_l1_max_w
    printf "    const WEATHER_LINE1_BEZEL_MAX_W = %d;\n", weather_l1_bezel_max_w
    printf "    const WEATHER_LINE2_MAX_W = %d;\n", weather_l2_max_w
    printf "    const WEATHER_LINE2_BEZEL_MAX_W = %d;\n\n", weather_l2_bezel_max_w

    printf "    const TOUCH_HR_W = %d;\n", touch_hr_w
    printf "    const TOUCH_HR_H = %d;\n", touch_hr_h
    printf "    const TOUCH_HR_X1 = %d;\n", touch_hr_x1
    printf "    const TOUCH_HR_X2 = %d;\n", touch_hr_x2
    printf "    const TOUCH_HR_Y1 = %d;\n", touch_hr_y1
    printf "    const TOUCH_HR_Y2 = %d;\n\n", touch_hr_y2

    printf "    const TOUCH_BATT_W = %d;\n", touch_batt_w
    printf "    const TOUCH_BATT_H = %d;\n", touch_batt_h
    printf "    const TOUCH_BATT_X1 = %d;\n", touch_batt_x1
    printf "    const TOUCH_BATT_X2 = %d;\n", touch_batt_x2
    printf "    const TOUCH_BATT_Y1 = %d;\n", touch_batt_y1
    printf "    const TOUCH_BATT_Y2 = %d;\n\n", touch_batt_y2

    printf "    const TOUCH_TEMP_W = %d;\n", touch_temp_w
    printf "    const TOUCH_TEMP_H = %d;\n", touch_temp_h
    printf "    const TOUCH_TEMP_X1 = %d;\n", touch_temp_x1
    printf "    const TOUCH_TEMP_X2 = %d;\n", touch_temp_x2
    printf "    const TOUCH_TEMP_Y1 = %d;\n", touch_temp_y1
    printf "    const TOUCH_TEMP_Y2 = %d;\n\n", touch_temp_y2

    printf "    const PEN_WIDTH_DEBUG = 1;\n"
    printf "}\n"
}' > "$TMP_OUT"
chmod 644 "$TMP_OUT"
mv "$TMP_OUT" "$MC_OUT"
