#!/bin/bash
set -euo pipefail

# Garmin Connect IQ Weather Condition Generator (pure bash + awk + od)
# Extracts exact CONDITION_* descriptions from $SDK_PATH/doc/Toybox/Weather.html
# and pre-splits each condition onto 1 or 2 lines using device FONT_SMALL TTF metrics
# and LayoutGenerated chord widths.

SDK_PATH=${1:-}
DEVICE=${2:-fenix8solar47mm}
if [ -z "$SDK_PATH" ]; then
    echo "Usage: $0 <sdk_path> [device]" >&2
    exit 1
fi

DOC_FILE="$SDK_PATH/doc/Toybox/Weather.html"
LAYOUT_FILE="source/layoutGenerated.mc"
MC_OUT="source/weatherGenerated.mc"

if [ ! -f "$DOC_FILE" ]; then
    echo "Error: SDK Weather documentation not found at $DOC_FILE" >&2
    exit 1
fi

if [ ! -f "$LAYOUT_FILE" ]; then
    echo "Error: Generated layout file not found at $LAYOUT_FILE" >&2
    exit 1
fi

SDK_REAL=$(cd "$SDK_PATH" && pwd -P)
CIQ_HOME=$(dirname "$(dirname "$SDK_REAL")")
SIM_JSON="$CIQ_HOME/Devices/$DEVICE/simulator.json"

if [ ! -f "$SIM_JSON" ]; then
    echo "Error: Device simulator.json not found at $SIM_JSON" >&2
    exit 1
fi

# 1. Read ppi and FONT_SMALL (fontSet "ww", name "small") from simulator.json
FONT_INFO=$(LC_ALL=C awk '
function json_str(line, key,    re, s) {
    re = "\"" key "\"[[:space:]]*:[[:space:]]*\"[^\"]*\""
    if (match(line, re)) {
        s = substr(line, RSTART, RLENGTH)
        sub("^[^\"]*\"" key "\"[[:space:]]*:[[:space:]]*\"", "", s)
        sub("\"$", "", s)
        return s
    }
    return ""
}
function json_num(line, key,    re, s) {
    re = "\"" key "\"[[:space:]]*:[[:space:]]*[0-9]+(\\.[0-9]+)?"
    if (match(line, re)) {
        s = substr(line, RSTART, RLENGTH)
        sub("^.*" key "\"[[:space:]]*:[[:space:]]*", "", s)
        return s
    }
    return ""
}
{
    if (ppi == "") {
        v = json_num($0, "ppi")
        if (v != "") ppi = v
    }
    if (!found_small) {
        fs = json_str($0, "fontSet")
        if (fs != "") in_ww = (fs == "ww")
        if (in_ww && $0 ~ /"fonts"[[:space:]]*:[[:space:]]*\[/) {
            in_ww_fonts = 1
            next
        }
        if (in_ww_fonts) {
            if ($0 ~ /\{/) {
                in_entry = 1
                e_file = ""
                e_name = ""
                e_size = ""
            }
            if (in_entry) {
                v = json_str($0, "filename")
                if (v != "") e_file = v
                v = json_str($0, "name")
                if (v != "") e_name = v
                v = json_num($0, "size")
                if (v != "") e_size = v
                if ($0 ~ /\}/) {
                    in_entry = 0
                    if (e_name == "small") {
                        small_file = e_file
                        small_size = e_size
                        found_small = 1
                    }
                }
            }
            if (!in_entry && $0 ~ /\]/) {
                in_ww_fonts = 0
                in_ww = 0
            }
        }
    }
}
END {
    if (ppi == "") {
        print "Error: Missing ppi in simulator.json" > "/dev/stderr"
        exit 1
    }
    if (!found_small || small_file == "" || small_size == "") {
        print "Error: Missing ww/small font entry in simulator.json" > "/dev/stderr"
        exit 1
    }
    printf "%s\t%s\t%s\n", ppi, small_file, small_size
}
' "$SIM_JSON")

IFS=$'\t' read -r PPI FONT_FILE FONT_SIZE <<< "$FONT_INFO"
TTF_FILE="$CIQ_HOME/Fonts/${FONT_FILE}.ttf"

if [ ! -f "$TTF_FILE" ]; then
    echo "Error: Font TTF not found at $TTF_FILE" >&2
    exit 1
fi

TMP_OUT=$(mktemp)
trap 'rm -f "$TMP_OUT"' EXIT

# 2. Parse LayoutGenerated constants, Weather.html, and raw TTF bytes in POSIX awk
od -An -v -tu1 "$TTF_FILE" | LC_ALL=C awk \
    -v ppi="$PPI" \
    -v font_size="$FONT_SIZE" \
    -v doc_path="$DOC_FILE" \
    -v layout_path="$LAYOUT_FILE" \
    -v ttf_path="$TTF_FILE" '
function u16(o) {
    return b[o] * 256 + b[o + 1]
}
function s16(o,    v) {
    v = b[o] * 256 + b[o + 1]
    return (v >= 32768) ? v - 65536 : v
}
function u32(o) {
    return ((b[o] * 256 + b[o + 1]) * 256 + b[o + 2]) * 256 + b[o + 3]
}
function tag4(o) {
    return sprintf("%c%c%c%c", b[o], b[o + 1], b[o + 2], b[o + 3])
}
function mod65536(v) {
    v = v % 65536
    if (v < 0) v += 65536
    return v
}
function ceil_val(x,    n) {
    n = int(x)
    return (x > n) ? n + 1 : n
}
function max2(a, c) {
    return (a >= c) ? a : c
}
function max0(a) {
    return (a > 0) ? a : 0
}
function glyph_id(cp,    i, ro, idx_pos, gid) {
    for (i = 0; i < seg_count; i++) {
        if (start_codes[i] <= cp && cp <= end_codes[i]) {
            ro = id_range_offsets[i]
            if (ro == 0) {
                return mod65536(cp + id_deltas[i])
            }
            idx_pos = iro_pos + i * 2 + ro + (cp - start_codes[i]) * 2
            gid = u16(idx_pos)
            return (gid != 0) ? mod65536(gid + id_deltas[i]) : 0
        }
    }
    return 0
}
function text_w(s,    len, i, cp, gid, metric_idx, adv, total) {
    total = 0.0
    len = length(s)
    for (i = 1; i <= len; i++) {
        if (i < len && substr(s, i, 2) == "\302\260") {
            cp = 176
            i++
        } else {
            cp = ord_byte[substr(s, i, 1)] + 0
        }
        gid = glyph_id(cp)
        metric_idx = (gid < num_hmetrics) ? gid : (num_hmetrics - 1)
        adv = u16(hmtx_off + metric_idx * 4)
        total += adv * px_size / units_per_em
    }
    return ceil_val(total)
}
function strip_html(s) {
    gsub(/<[^>]*>/, "", s)
    gsub(/&lt;/, "<", s)
    gsub(/&gt;/, ">", s)
    gsub(/&quot;/, "\"", s)
    gsub(/&#39;/, "\047", s)
    gsub(/&#x27;/, "\047", s)
    gsub(/&amp;/, "\\&", s)
    gsub(/[[:space:]]+/, " ", s)
    sub(/^ /, "", s)
    sub(/ $/, "", s)
    return s
}
function mc_escape(s,    out, i, ch) {
    out = ""
    for (i = 1; i <= length(s); i++) {
        ch = substr(s, i, 1)
        if (ch == "\\") {
            out = out "\\\\"
        } else if (ch == "\"") {
            out = out "\\\""
        } else {
            out = out ch
        }
    }
    return out
}
function is_better(b1, r1, m1, w1, b2, r2, m2, w2) {
    if (b1 != b2) return b1 < b2
    if (r1 != r2) return r1 < r2
    if (m1 != m2) return m1 < m2
    return w1 < w2
}
function split_condition(const_name, desc,    n_cands, cl1, cl2, dlen, i, has_best, best_l1, best_l2, best_b, best_r, best_m, best_w1, l1_suf, l2, w1, w2, b_ov, r_ov, m_rel, recon) {
    if (const_name == "CONDITION_UNKNOWN") {
        out_l1 = ""
        out_l2 = ""
        return
    }
    if (text_w(temp_sample " " desc) <= w_1line) {
        out_l1 = desc
        out_l2 = ""
        return
    }
    n_cands = 1
    cl1[0] = ""
    cl2[0] = desc
    dlen = length(desc)
    for (i = 1; i <= dlen; i++) {
        if (substr(desc, i, 1) == " ") {
            cl1[n_cands] = substr(desc, 1, i - 1)
            cl2[n_cands] = substr(desc, i + 1)
            n_cands++
        }
    }
    has_best = 0
    for (i = 0; i < n_cands; i++) {
        l1_suf = cl1[i]
        l2 = cl2[i]
        w1 = (l1_suf != "") ? text_w(temp_sample " " l1_suf) : text_w(temp_sample)
        w2 = text_w(l2)
        b_ov = max0(w1 - w_l1_bezel) + max0(w2 - w_l2_bezel)
        r_ov = max0(w1 - w_l1_ring) + max0(w2 - w_l2_ring)
        m_rel = max2(w1 / (w_l1_ring + 0.0), w2 / (w_l2_ring + 0.0))
        if (!has_best || is_better(b_ov, r_ov, m_rel, w1, best_b, best_r, best_m, best_w1)) {
            has_best = 1
            best_b = b_ov
            best_r = r_ov
            best_m = m_rel
            best_w1 = w1
            best_l1 = l1_suf
            best_l2 = l2
        }
    }
    if (best_l1 != "" && best_l2 != "") {
        recon = best_l1 " " best_l2
    } else if (best_l1 != "") {
        recon = best_l1
    } else {
        recon = best_l2
    }
    if (recon != desc) {
        print "Error: Split reconstruction mismatch for " const_name ": \047" recon "\047 != \047" desc "\047" > "/dev/stderr"
        exit 1
    }
    out_l1 = best_l1
    out_l2 = best_l2
}
FNR == 1 {
    file_idx++
}
file_idx == 1 {
    if (match($0, /const[[:space:]]+WEATHER_(MAX_W|LINE1_MAX_W|LINE1_BEZEL_MAX_W|LINE2_MAX_W|LINE2_BEZEL_MAX_W)[[:space:]]*=[[:space:]]*[0-9]+[[:space:]]*;/)) {
        line_tok = substr($0, RSTART, RLENGTH)
        sub(/^const[[:space:]]+/, "", line_tok)
        sub(/[[:space:]]*;$/, "", line_tok)
        eq_pos = index(line_tok, "=")
        cname = substr(line_tok, 1, eq_pos - 1)
        cval = substr(line_tok, eq_pos + 1)
        gsub(/[[:space:]]+/, "", cname)
        gsub(/[[:space:]]+/, "", cval)
        layout_const[cname] = cval + 0
    }
    next
}
file_idx == 2 {
    doc_html = doc_html "\n" $0
    next
}
file_idx == 3 {
    for (i = 1; i <= NF; i++) {
        b[nb++] = $i + 0
    }
}
END {
    # Validate layout constants
    req_consts[0] = "WEATHER_MAX_W"
    req_consts[1] = "WEATHER_LINE1_MAX_W"
    req_consts[2] = "WEATHER_LINE1_BEZEL_MAX_W"
    req_consts[3] = "WEATHER_LINE2_MAX_W"
    req_consts[4] = "WEATHER_LINE2_BEZEL_MAX_W"
    for (i = 0; i < 5; i++) {
        if (!(req_consts[i] in layout_const)) {
            print "Error: Missing constant " req_consts[i] " in " layout_path > "/dev/stderr"
            exit 1
        }
        if (layout_const[req_consts[i]] <= 0) {
            print "Error: Non-positive constant " req_consts[i] " in " layout_path > "/dev/stderr"
            exit 1
        }
    }
    w_1line = layout_const["WEATHER_MAX_W"]
    w_l1_ring = layout_const["WEATHER_LINE1_MAX_W"]
    w_l1_bezel = layout_const["WEATHER_LINE1_BEZEL_MAX_W"]
    w_l2_ring = layout_const["WEATHER_LINE2_MAX_W"]
    w_l2_bezel = layout_const["WEATHER_LINE2_BEZEL_MAX_W"]

    # Build ASCII byte lookup table
    for (c = 1; c < 128; c++) {
        ord_byte[sprintf("%c", c)] = c
    }

    # Parse TTF tables
    if (nb < 12) {
        print "Error: Invalid TTF file " ttf_path > "/dev/stderr"
        exit 1
    }
    num_tables = u16(4)
    if (12 + num_tables * 16 > nb) {
        print "Error: Truncated TTF table directory in " ttf_path > "/dev/stderr"
        exit 1
    }
    for (i = 0; i < num_tables; i++) {
        off = 12 + i * 16
        tname = tag4(off)
        table_off[tname] = u32(off + 8)
    }
    req_tables[0] = "head"
    req_tables[1] = "hhea"
    req_tables[2] = "cmap"
    req_tables[3] = "hmtx"
    for (i = 0; i < 4; i++) {
        if (!(req_tables[i] in table_off)) {
            print "Error: Missing TTF table \047" req_tables[i] "\047 in " ttf_path > "/dev/stderr"
            exit 1
        }
    }
    units_per_em = u16(table_off["head"] + 18)
    num_hmetrics = u16(table_off["hhea"] + 34)
    if (units_per_em <= 0 || num_hmetrics <= 0) {
        print "Error: Invalid TTF metrics (unitsPerEm=" units_per_em ", numberOfHMetrics=" num_hmetrics ") in " ttf_path > "/dev/stderr"
        exit 1
    }
    hmtx_off = table_off["hmtx"]

    cmap_off = table_off["cmap"]
    num_subtables = u16(cmap_off + 2)
    sub_off = -1
    for (i = 0; i < num_subtables; i++) {
        plat = u16(cmap_off + 4 + i * 8)
        enc = u16(cmap_off + 6 + i * 8)
        rel = u32(cmap_off + 8 + i * 8)
        if ((plat == 3 && enc == 1) || plat == 0) {
            if (u16(cmap_off + rel) == 4) {
                sub_off = cmap_off + rel
                break
            }
        }
    }
    if (sub_off < 0) {
        print "Error: Missing cmap format 4 subtable in " ttf_path > "/dev/stderr"
        exit 1
    }

    seg_count = int(u16(sub_off + 6) / 2)
    iro_pos = sub_off + 16 + 6 * seg_count
    for (i = 0; i < seg_count; i++) {
        end_codes[i] = u16(sub_off + 14 + i * 2)
        start_codes[i] = u16(sub_off + 16 + 2 * seg_count + i * 2)
        id_deltas[i] = s16(sub_off + 16 + 4 * seg_count + i * 2)
        id_range_offsets[i] = u16(iro_pos + i * 2)
    }

    px_size = (font_size + 0.0) * (ppi + 0.0) / 72.0
    temp_sample = "28\302\260"

    # Extract CONDITION_* rows from SDK Weather.html
    rest = doc_html
    n_entries = 0
    while (match(rest, /<tr[^>]*id="CONDITION_[A-Z0-9_]+-const"[^>]*>/)) {
        open_tag = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        tr_end = index(rest, "</tr>")
        if (tr_end == 0) {
            print "Error: Unterminated <tr> for row " open_tag > "/dev/stderr"
            exit 1
        }
        row_body = substr(rest, 1, tr_end - 1)
        rest = substr(rest, tr_end + 5)

        if (!match(open_tag, /id="CONDITION_[A-Z0-9_]+-const"/)) {
            continue
        }
        const_name = substr(open_tag, RSTART + 4, RLENGTH - 11)

        n_cells = 0
        cell_rest = row_body
        while (match(cell_rest, /<td[^>]*>/)) {
            cell_rest = substr(cell_rest, RSTART + RLENGTH)
            td_end = index(cell_rest, "</td>")
            if (td_end == 0) {
                print "Error: Unterminated <td> for " const_name > "/dev/stderr"
                exit 1
            }
            n_cells++
            cells[n_cells] = strip_html(substr(cell_rest, 1, td_end - 1))
            cell_rest = substr(cell_rest, td_end + 5)
        }
        if (n_cells != 4) {
            print "Error: Expected 4 table cells for " const_name ", found " n_cells > "/dev/stderr"
            exit 1
        }
        if (cells[1] != const_name) {
            print "Error: Mismatched constant name: row id=" const_name ", cell=" cells[1] > "/dev/stderr"
            exit 1
        }
        if (cells[2] !~ /^[0-9]+$/) {
            print "Error: Non-integer value \047" cells[2] "\047 for " const_name > "/dev/stderr"
            exit 1
        }
        if (cells[4] == "") {
            print "Error: Empty description for " const_name > "/dev/stderr"
            exit 1
        }
        val = cells[2] + 0
        if (val in entry_name) {
            print "Error: Duplicate CONDITION_* value " val " (" const_name ")" > "/dev/stderr"
            exit 1
        }
        entry_name[val] = const_name
        entry_desc[val] = cells[4]
        n_entries++
    }

    if (n_entries == 0) {
        print "Error: No CONDITION_* rows found in " doc_path > "/dev/stderr"
        exit 1
    }
    for (idx = 0; idx < n_entries; idx++) {
        if (!(idx in entry_name)) {
            print "Error: Non-contiguous CONDITION_* values: missing " idx > "/dev/stderr"
            exit 1
        }
        split_condition(entry_name[idx], entry_desc[idx])
        line1[idx] = out_l1
        line2[idx] = out_l2
    }

    print "// Generated by scripts/generate_weather.sh from SDK doc/Toybox/Weather.html and device FONT_SMALL metrics"
    print "import Toybox.Lang;"
    print ""
    print "module WeatherGenerated {"
    print "    const CONDITION_LINE1 = ["
    for (idx = 0; idx < n_entries; idx++) {
        comma = (idx < n_entries - 1) ? "," : ""
        printf "        \"%s\"%s // %d: %s\n", mc_escape(line1[idx]), comma, idx, entry_name[idx]
    }
    print "    ] as Array<String>;"
    print ""
    print "    const CONDITION_LINE2 = ["
    for (idx = 0; idx < n_entries; idx++) {
        comma = (idx < n_entries - 1) ? "," : ""
        printf "        \"%s\"%s // %d: %s\n", mc_escape(line2[idx]), comma, idx, entry_name[idx]
    }
    print "    ] as Array<String>;"
    print "}"
}
' "$LAYOUT_FILE" "$DOC_FILE" - > "$TMP_OUT"

chmod 644 "$TMP_OUT"
mv "$TMP_OUT" "$MC_OUT"
echo "Generated $MC_OUT from $DOC_FILE ($DEVICE FONT_SMALL)"
