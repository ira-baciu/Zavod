if(figure_view_id>=0) {
   zv_figure_reveal_draw(
    figure_view_id,
    zv_figure_rarity(figure_view_id),
    figure_view_time,
    false
);
    exit;
}
if(!instance_exists(obj_day1_dialogue) && !zv_onboarding_active()) zv_toast_draw();
if (panel == "none") {
    zv_onboarding_draw();
    var gacha = instance_find(obj_gacha, 0);
    if ((zv_onboarding_active() && global.zv_tutorial.key == "prologue")
        || (gacha != noone && gacha.screen_state == "lore")) {
        draw_fit(spr_icon_settings, settings_icon_x, icons_y, icon_size, icon_size);
    }
}

if (room == rm_home && !global.input_locked && panel == "none" && !zv_room_transition_active()) {
    draw_set_font(fnt_pixel);
    draw_set_halign(fa_right);
    draw_set_valign(fa_bottom);
    draw_set_color(zv_hud_purple());
    draw_set_alpha(0.8);
    draw_rectangle(290, 196, 378, 211, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_text_transformed(374, 208, "Right / D: Go outside", 0.65, 0.65, 0);
}

var intro = instance_find(obj_day_intro, 0);
var intro_hides_hud = intro != noone && (intro.intro_stage == 0 || zv_onboarding_active());
if (room != rm_menu && !intro_hides_hud && (panel == "none" || panel == "store")) {
    draw_set_font(fnt_pixel);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var slots = [0, 0, 0];
    for (var i = array_length(global.zv_hud_changes) - 1; i >= 0; i--) {
        var change = global.zv_hud_changes[i];
        var px = 62 + 38 * slots[change.row];
        slots[change.row]++;
        if (px > 290) continue;
        var py = round(12 + 21 * change.row - 10 * (1 - change.remaining / 1.2));
        var label = (change.amount > 0 ? "+" : "-") + string(abs(change.amount));
        var accent = change.amount > 0 ? make_color_rgb(99, 217, 210) : make_color_rgb(194, 155, 225);
        var fade = min(1, change.remaining / 0.3);
        var scale = 0.8;

        if (change.low) {
            // Keep the status warning red and use the sign color as a subtle outline.
            draw_set_alpha(fade * 0.65);
            draw_set_color(accent);
            draw_text_transformed(px - 1, py, label, scale, scale, 0);
            draw_text_transformed(px + 1, py, label, scale, scale, 0);
        }
        draw_set_alpha(fade);
        draw_set_color(c_black);
        draw_text_transformed(px + 1, py + 1, label, scale, scale, 0);
        draw_set_color(change.low ? make_color_rgb(211, 87, 101) : accent);
        draw_text_transformed(px, py, label, scale, scale, 0);
    }
}

// Fixed GUI position: this label does not scroll with the street camera.
var day_gacha = instance_find(obj_gacha, 0);
var day_gacha_busy = day_gacha != noone && day_gacha.screen_state != "idle";
if ((room == rm_home || room == rm_street || room == rm_gacha)
    && variable_global_exists("day") && panel == "none" && notice_time <= 0
    && !global.input_locked && !intro_hides_hud && !instance_exists(obj_day_intro)
    && !instance_exists(obj_day1_dialogue) && !zv_onboarding_active()
    && !day_gacha_busy && !zv_room_transition_active()) {
    draw_set_font(fnt_pixel);
    draw_set_halign(fa_left);
    draw_set_valign(fa_bottom);
    var day_label = "Day " + string(global.day);
    var day_scale = 0.85;
    var day_x = 8;
    var day_y = display_get_gui_height() - 8;
    draw_set_alpha(0.85);
    draw_set_color(zv_hud_purple());
    draw_rectangle(day_x - 4, day_y - string_height(day_label) * day_scale - 3,
        day_x + string_width(day_label) * day_scale + 4, day_y + 3, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_text_transformed(day_x, day_y, day_label, day_scale, day_scale, 0);
}

if (global.zv_fade > 0) {
    draw_set_alpha(global.zv_fade);
    draw_set_color(c_black);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
}

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
