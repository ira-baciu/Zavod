zv_street_draw();

if (room != rm_street || global.input_locked || panel != "none" || zv_room_transition_active()) exit;
var entrance = instance_find(obj_gacha_intrance, 0);
var hero = instance_find(obj_player, 0);
if (entrance == noone || hero == noone) exit;
if (hero.x < entrance.bbox_left - 12 || hero.x > entrance.bbox_right + 12) exit;

var label = "Press G to enter";
var scale = 0.75;
var label_x = round((entrance.bbox_left + entrance.bbox_right) / 2);
var label_y = entrance.bbox_top - 5;
draw_set_font(fnt_pixel);
var half_width = ceil(string_width(label) * scale / 2);
if (label_x + half_width >= hero.bbox_left && label_x - half_width <= hero.bbox_right
    && label_y >= hero.bbox_top && label_y - string_height(label) * scale <= hero.bbox_bottom) {
    label_y = hero.bbox_top - 5;
}
draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_bottom);
draw_text_transformed(label_x, label_y, label, scale, scale, 0);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);
