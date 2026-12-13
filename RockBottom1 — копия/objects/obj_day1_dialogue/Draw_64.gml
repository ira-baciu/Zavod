var ui = instance_find(obj_ui, 0);
if (ui != noone && ui.panel != "none") exit;
draw_set_alpha(1);draw_set_color(c_white);draw_set_font(fnt_pixel);
draw_set_halign(fa_left);draw_set_valign(fa_top);
if(screen_mode=="ending") {
    draw_set_color(c_black);draw_rectangle(0,0,384,216,false);draw_set_color(c_white);
    if(ending_page==0) {
        var sc=min(384/sprite_get_width(ending_sprite),216/sprite_get_height(ending_sprite));
        draw_sprite_ext(ending_sprite,0,(384-sprite_get_width(ending_sprite)*sc)/2+sprite_get_xoffset(ending_sprite)*sc,
            (216-sprite_get_height(ending_sprite)*sc)/2+sprite_get_yoffset(ending_sprite)*sc,sc,sc,0,c_white,1);
    } else {
        var story_text=ending_story_pages[ending_story_index];
        var story_h=string_height_ext(story_text,-1,328/1.1)*1.1;
        draw_set_halign(fa_center);
        zv_type_draw(typewriter,192,98-story_h/2,1.1,true);
        draw_set_halign(fa_left);
    }
    draw_set_color(c_black);draw_rectangle(0,200,384,216,false);draw_set_color(c_white);
    draw_set_halign(fa_center);
    if(ending_page==1 && array_length(ending_story_pages)>1)
        draw_text_transformed(192,183,"Left / Right: Turn page",0.65,0.65,0);
    var ending_hint=(ending_page==1 && !zv_type_done(typewriter))
        ? "Space / Enter: Show all" : "Space: Picture / Text    Enter: Main Menu";
    draw_text_transformed(192,202,ending_hint,0.65,0.65,0);
    draw_set_halign(fa_left);
} else if(screen_mode=="narrator") {
    zv_box_text("Narrator",pages[page_index],"Space / Enter: Next",typewriter);
} else if(!is_undefined(current_node)) {
    if(current_node.kind=="line") {
        draw_portrait(352, 132);
        zv_box_text(current_node.speaker,pages[page_index],"Space / Enter: Next",typewriter);
    } else if(current_node.kind=="choice") {
        // Scroll long choices instead of shrinking their text.
        var opts=current_node.options;var sc=1;var first=0;var used=0;
        var row_budget = portrait_sprite == -1 ? 142 : min(142, 176 - sprite_get_height(portrait_sprite));
        for(var i=0;i<=choice_index;i++) {
            used+=string_height_ext(opts[i].text,-1,280)*sc+9;
            while(used>row_budget && first<i) {
                used-=string_height_ext(opts[first].text,-1,280)*sc+9;
                first++;
            }
        }
        var last=first;var total=0;
        while(last<array_length(opts)) {
            var row_h=string_height_ext(opts[last].text,-1,280)*sc+9;
            if(last>first && total+row_h>row_budget) break;
            total+=row_h;last++;
        }
        var top=max(8,208-total-32);
        draw_portrait(352, top);
        draw_set_color(c_white);draw_sprite_stretched(spr_dialogues,0,32,top,320,208-top);
        draw_set_color(c_black);
        draw_text_transformed(44, top + 5, "Up / Down or W / S    Enter: Confirm", 0.7, 0.7, 0);
        var yy=top+24;
        for(var i=first;i<last;i++) {
            var option_height = string_height_ext(opts[i].text, -1, 280);
            if (i == choice_index) {
                draw_set_color(zv_hud_purple());
                draw_set_alpha(0.46);
                draw_rectangle(40, yy - 2, 340, yy + option_height + 3, false);
                draw_set_color(c_black);
                draw_set_alpha(1);
                draw_text(42, yy, ">");
            }
            draw_text_ext(54, yy, opts[i].text, -1, 280);
            yy += option_height + 9;
        }

    }
}
zv_toast_draw();
draw_set_color(c_white);draw_set_alpha(1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_font(-1);
