screen_mode="dialogue"; ctx=undefined; current_node=undefined; npc_owner=noone;
choice_index=0; input_delay=0.15; page_index=0; pages=[""];
ending_time=0; ending_page=0; ending_sprite=-1; ending_key="";
narrator_lines=[];narrator_index=0;
global.input_locked=true;
portrait_pair = [];
portrait_sprite = -1;
portrait_hold = 0;
typewriter=zv_type_create();

react_to_choice = function() {
    // Explicit reactions follow the authored branches. Unlisted answers keep the current portrait.
    static reactions = {
        p007: [0, -1],
        p012: [1, -1],
        p023: [-1, -1],
        p036: [1, -1],
        p053: [0, 1],
        p058: [1, -1],
        p070: [-1, 0],
        p075: [-1, 0],
        p087: [-1, 0],
        p093: [1, -1],
        p107: [-1, 0],
        p115: [-1, 1, 0],
        p131: [-1, 1],
        p140: [0, -1],
        p146: [-1, 0],
        p155: [1, -1],
        p171: [-1, 0],
        p179: [1, 0],
        p189: [1, -1],
        p202: [1, -1],
        p211: [1, 0],
        p227: [1, -1],
        p251: [0, -1],
        p256: [1, 1],
        p281: [-1, 1],
        p293: [-1, 0],
        p302: [-1, 1],
        p339: [0, 1, 0],
        p345: [-1, 1],
        p368: [-1, 0],
        p377: [-1, 1],
        p388: [1, 0],
        p401: [-1, 1],
        p406: [1, -1],
        p419: [1, 0, 1],
        p438: [-1, 0],
        p447: [0, 1],
        p466: [1, 0],
        p481: [-1, 0],
        p495: [0, 1],
        p500: [0, 1],
        p512: [0, 1],
        p517: [0, 1],
        p522: [0, 1],
        p535: [0, 1],
        p540: [0, 1],
        p559: [0, 1],
        p616: [-1, 1],
        p629: [1, 0],
        p677: [1, 0, 1],
        p692: [1, 0],
        p704: [-1, 0],
        p713: [1, 1],
        p737: [1, 0]
    };
    var row = variable_struct_get(reactions, ctx.node_id);
    if (is_undefined(row) || row[choice_index] == 0 || array_length(portrait_pair) == 0) return false;
    portrait_sprite = portrait_pair[row[choice_index] > 0 ? 0 : 1];
    return true;
};

draw_portrait = function(_right, _top) {
    if (portrait_sprite == -1) return;
    var px = _right - 4 - sprite_get_width(portrait_sprite) + sprite_get_xoffset(portrait_sprite);
    var py = _top - sprite_get_height(portrait_sprite) + sprite_get_yoffset(portrait_sprite);
    draw_sprite(portrait_sprite, 0, px, py);
};
refresh_node=function() {
    current_node=zv_story_current(ctx,global.zv_flags); choice_index=0;page_index=0;input_delay=0.12;
    if(current_node.kind=="line") {
        pages=zv_pages(current_node.text,296,36);
        zv_type_prepare(typewriter,pages[0],296);
    }
    if(current_node.kind!="finish") return;
    var result=current_node; variable_struct_set(global.zv_done,ctx.encounter_id,true);
    if(instance_exists(npc_owner)) with(npc_owner) instance_destroy();
    if(result.outcome=="skip_to_day14") {
        variable_struct_set(global.zv_flags,"tycoon_escaped",true);zv_ach_check();
        global.input_locked=false;instance_destroy();zv_next_day(14);return;
    }
    if(result.outcome!="continue") {
        var route=variable_struct_exists(result,"route") ? result.route : "";
        if(route=="tycoon_stay") variable_struct_set(global.zv_flags,"tycoon_stayed_alive",true);
        zv_end(result.outcome,route);return;
    }
    zv_ach_check();
    if(zv_story_can_sleep(global.zv_content,global.day,global.zv_flags,global.zv_done)) {
        var key=string(global.day);
        if(!zv_story_flag(global.zv_outros,key)) {
            variable_struct_set(global.zv_outros,key,true);
            narrator_lines=global.zv_content.story.days[global.day-1].outro;
            if(array_length(narrator_lines)>0) {
                screen_mode="narrator";narrator_index=0;page_index=0;
                pages=zv_pages(narrator_lines[0].text,296,36);
                zv_type_prepare(typewriter,pages[0],296);return;
            }
        }
    }
    global.input_locked=false;instance_destroy();
};
begin_dialogue=function(_id,_owner) {
    npc_owner=_owner;ctx=zv_story_context(global.zv_content,_id);
    static portraits = {
            old_woman: [spr_npc_full_babka_satisfied, spr_npc_full_babka_dissatisfied],
            beauty: [spr_npc_full_beauty_satisfied, spr_npc_full_beauty_dissatisfied],
            child: [spr_npc_full_child_satisfied, spr_npc_full_child_dissatisfied],
            dealer: [spr_npc_full_dill_satisfied, spr_npc_full_dill_dissatisfied],
            janitor: [spr_npc_full_janitor_satisfied, spr_npc_full_janitor_dissatisfied],
            perv: [spr_npc_full_perv_satisfied, spr_npc_full_perv_dissatisfied],
            believer: [spr_npc_full_religious_satisfied, spr_npc_full_religious_dissatisfied],
            rich_kid: [spr_npc_full_rich_kid_satisfied, spr_npc_full_rich_kid_dissatisfied],
            shopkeeper: [spr_npc_full_shopkeeper_satisfied, spr_npc_full_shopkeeper_dissatisfied],
            tycoon: [spr_npc_full_tycoon_satisfied, spr_npc_full_tycoon_dissatisfied]
    };
    portrait_pair = variable_struct_get(portraits, ctx.encounter.role);
    if (is_undefined(portrait_pair)) portrait_pair = [];
    portrait_sprite = array_length(portrait_pair) > 0 ? portrait_pair[0] : -1;
    refresh_node();
};
