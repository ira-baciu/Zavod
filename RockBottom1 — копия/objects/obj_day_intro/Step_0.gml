if (zv_room_transition_active()) exit;
var ui = instance_find(obj_ui, 0);
if (ui != noone && ui.panel != "none") exit;
if(zv_onboarding_active() || global.zv_tutorial_cooldown>0) exit;
if(intro_stage==0) {
    banner_time-=delta_time/1000000;
    if(banner_time>0) exit;
    if(array_length(intro_lines)==0) {global.input_locked=false;instance_destroy();exit;}
    intro_stage=1;pages=zv_pages(intro_lines[0].text,296,36);
    zv_type_prepare(typewriter,pages[0],296);
    if(global.day==1 && !global.zv_onboarding.home) zv_onboarding_begin("home");
    exit;
}
zv_type_tick(typewriter,delta_time/1000000);
var clicked = mouse_check_button_pressed(mb_left);
if (clicked && ui != noone) {
    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);
    if (point_in_rectangle(mx, my, ui.settings_icon_x, ui.icons_y,
        ui.settings_icon_x + ui.icon_size, ui.icons_y + ui.icon_size)) clicked = false;
}
if (!(keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter) || clicked)) exit;
if(zv_type_reveal_press(typewriter,true)) exit;
if(page_index+1<array_length(pages)) {page_index++;zv_type_prepare(typewriter,pages[page_index],296);exit;}
if(global.day==1 && intro_index==1) zv_money(-40);
intro_index++;page_index=0;
if(intro_index>=array_length(intro_lines)) {global.input_locked=false;instance_destroy();exit;}
pages=zv_pages(intro_lines[intro_index].text,296,36);
zv_type_prepare(typewriter,pages[0],296);
