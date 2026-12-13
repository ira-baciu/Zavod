var ui = instance_find(obj_ui, 0);
if (zv_room_transition_active() || (ui != noone && ui.panel != "none")) exit;
var dt=delta_time/1000000; input_delay=max(0,input_delay-dt);
if(screen_mode=="ending") {
    ending_time+=dt;
    if(ending_page==1) zv_type_tick(typewriter,dt);
    if(ending_time<0.5) exit;
    var confirm=keyboard_check_pressed(vk_space)||keyboard_check_pressed(vk_enter);
    if(ending_page==1 && zv_type_reveal_press(typewriter,confirm)) exit;
    if(keyboard_check_pressed(vk_space)) {
        ending_page=1-ending_page;
        if(ending_page==1) zv_type_prepare(typewriter,ending_story_pages[ending_story_index],328,1.1);
    }
    if(ending_page==1) {
        var old_index=ending_story_index;
        if(keyboard_check_pressed(vk_right)) ending_story_index=min(array_length(ending_story_pages)-1,ending_story_index+1);
        if(keyboard_check_pressed(vk_left)) ending_story_index=max(0,ending_story_index-1);
        if(old_index!=ending_story_index) zv_type_prepare(typewriter,ending_story_pages[ending_story_index],328,1.1);
    }
    if(keyboard_check_pressed(vk_enter)) {global.input_locked=false;global.zv_ending=false;zv_room_change(rm_menu);}
    exit;
}
if(screen_mode=="narrator" || (!is_undefined(current_node) && current_node.kind=="line")) zv_type_tick(typewriter,dt);
if(input_delay>0) exit;
var advance=keyboard_check_pressed(vk_space)||keyboard_check_pressed(vk_enter);
if(screen_mode=="narrator") {
    if(!advance) exit;
    if(zv_type_reveal_press(typewriter,advance)) exit;
    if(page_index+1<array_length(pages)) {page_index++;zv_type_prepare(typewriter,pages[page_index],296);exit;}
    narrator_index++;page_index=0;
    if(narrator_index>=array_length(narrator_lines)) {global.input_locked=false;instance_destroy();exit;}
    pages=zv_pages(narrator_lines[narrator_index].text,296,36);
    zv_type_prepare(typewriter,pages[0],296);input_delay=0.12;exit;
}
if(is_undefined(current_node)) exit;
if (portrait_hold > 0) {
    portrait_hold = max(0, portrait_hold - dt);
    if (portrait_hold > 0) exit;
} else if(current_node.kind=="choice") {
    var count=array_length(current_node.options);
    if((keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")))) choice_index=(choice_index+count-1) mod count;
    if((keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")))) choice_index=(choice_index+1) mod count;
    if(!keyboard_check_pressed(vk_enter)) exit;
    zv_sfx(snd_buttons);
    if (react_to_choice()) {
        var next_node = variable_struct_get(ctx.encounter.nodes, current_node.options[choice_index].next);
        if (next_node.kind == "finish") {
            // Let a final answer show its reaction even if the NPC has no reply.
            portrait_hold = 0.45;
            exit;
        }
    }
} else {
    if(!advance) exit;
    if(zv_type_reveal_press(typewriter,advance)) exit;
    if(page_index+1<array_length(pages)) {page_index++;zv_type_prepare(typewriter,pages[page_index],296);exit;}
}
zv_story_advance(ctx,choice_index,global.zv_flags,zv_apply);
if(global.zv_ending) exit;
zv_ach_check();
if(!zv_check_zero()) exit;
refresh_node();
