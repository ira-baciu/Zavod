var dt = min(delta_time / 1000000, 0.1);
if (zv_room_transition_active()) {
    zv_room_transition_tick(dt);
    exit;
}

// Открывающий щелчок не закрывает просмотр; закрывающий не открывает его снова.
if(!mouse_check_button(mb_left)) figure_view_click_blocked=false;
if(figure_view_id>=0) {
    figure_view_time+=dt;
    global.input_locked=true;
    if(figure_view_time>=0.18 && (mouse_check_button_pressed(mb_left)
        || keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter)
        || keyboard_check_pressed(vk_escape))) {
        figure_view_id=-1;figure_view_click_blocked=true;
        zv_sync_input_lock();
    }
    exit;
}

if (panel == "none") zv_onboarding_tick();
var intro = instance_find(obj_day_intro, 0);
if (intro == noone || (intro.intro_stage != 0 && !zv_onboarding_active())) {
    for (var i = array_length(global.zv_hud_changes) - 1; i >= 0; i--) {
        var change = global.zv_hud_changes[i];
        change.remaining -= dt;
        if (change.remaining <= 0) array_delete(global.zv_hud_changes, i, 1);
    }
}
for (var i = array_length(global.zv_coin_bursts) - 1; i >= 0; i--) {
    var burst = global.zv_coin_bursts[i];
    burst.age += dt;
    if (burst.age >= 0.48) array_delete(global.zv_coin_bursts, i, 1);
}
// Таймер очереди достижений работает и во время диалогов.
if(array_length(global.zv_toasts)>0) {
    if(global.zv_toast_time<=0) {global.zv_toast_time=3;zv_sfx(snd_achives);}
    global.zv_toast_time-=min(delta_time/1000000,0.1);
    if(global.zv_toast_time<=0) array_delete(global.zv_toasts,0,1);
}
if(room!=rm_menu && variable_global_exists("money")) {
    var rate=1-exp(-12*delta_time/1000000);
    shown_money=lerp(shown_money,global.money,rate);
    shown_hp=lerp(shown_hp,global.hp,rate);shown_mp=lerp(shown_mp,global.mp,rate);
}
// Уменьшаем время показа временного сообщения.
if (notice_time > 0)
{
    notice_time = max(0, notice_time - delta_time / 1000000);
}

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);
var clicked = mouse_check_button_pressed(mb_left);
var cancel = keyboard_check_pressed(vk_escape);
var dialogue = instance_find(obj_day1_dialogue, 0);
var gacha = instance_find(obj_gacha, 0);
var intro_line = intro != noone && intro.intro_stage != 0;
var dialogue_settings = (dialogue != noone && dialogue.screen_mode != "ending")
    || intro_line || zv_onboarding_active() || (gacha != noone && gacha.screen_state == "lore");
if (intro_line && clicked && panel != "none") mouse_clear(mb_left);
if (global.input_locked && !dialogue_settings) {
    slider_dragging = false;
    exit;
}

if (cancel && (panel == "rules" || panel == "settings" || panel == "store")) {
    panel = panel == "rules" ? rules_return : "none";
    slider_dragging = false;
    notice_time = 0;
    exit;
}

zv_street_click();
if(clicked && panel!="none") zv_sfx(snd_buttons);
if(panel=="start_choice") {
    var has_save=zv_has_save();
    if(keyboard_check_pressed(vk_up)||keyboard_check_pressed(vk_down)) menu_choice=has_save ? 1-menu_choice : 0;
    if(keyboard_check_pressed(vk_escape)) {panel="none";exit;}
    if(keyboard_check_pressed(vk_enter)) {
        zv_sfx(snd_buttons);
        if(menu_choice==1 && has_save) {if(!zv_continue()) {notice="Save could not be loaded.";notice_time=3;}}
        else scr_new_game();
    }
    exit;
}
if(panel=="achievements") {
    var total=0;var list=global.zv_content.achievements.achievements;
    for(var ai=0;ai<array_length(list);ai++) if(zv_story_flag(global.zv_profile.unlocked,list[ai].id)) total++;
    if(mouse_wheel_up()||keyboard_check_pressed(vk_up)) ach_scroll--;
    if(mouse_wheel_down()||keyboard_check_pressed(vk_down)) ach_scroll++;
    var ach_rect=zv_ach_layout();
    ach_scroll=clamp(ach_scroll,0,max(0,total-ach_rect.rows));
    if(keyboard_check_pressed(vk_escape)|| (clicked && point_in_rectangle(mx,my,ach_rect.close_x-4,ach_rect.close_y-3,ach_rect.close_x+45,ach_rect.close_y+14))) panel="none";
    exit;
}
if(room==rm_home && panel=="none" && keyboard_check_pressed(ord("H"))) {
    var saved = zv_save();
    notice = saved ? "Game saved." : "Save failed. Check browser storage permissions.";
    notice_time = saved ? 2 : 5;
    zv_sfx(snd_buttons);
}

// Правила закрываются любым нажатием.
if (panel == "rules")
{
    if (clicked)
    {
        panel = rules_return;
    }
}
// Настройки.
else if (panel == "settings")
{
    if (clicked)
    {
        // Проверяем дорожку громкости.
        if (point_in_rectangle(
            mx, my,
            slider_left - slider_handle_w / 2,
            slider_y - slider_handle_h / 2,
            slider_right + slider_handle_w / 2,
            slider_y + slider_handle_h / 2
        ))
        {
            slider_dragging = true;
        }
        else
        {
            // Проверяем кнопки настроек.
            for (var i = 0; i < 3; i++)
            {
                if (point_in_rectangle(
                    mx, my,
                    settings_button_x,
                    settings_button_ys[i],
                    settings_button_x + settings_button_w,
                    settings_button_ys[i] + settings_button_h
                ))
                {
                    // Restart.
                    if (i == 0)
                    {
                        panel = "none";
                        slider_dragging = false;
                        panel = "start_choice";
                        menu_choice=0;
                        exit;
                    }

                    // Rules.
                    if (i == 1)
                    {
                        rules_return = "settings";
                        panel = "rules";
                    }

                    // Menu.
                    if (i == 2)
                    {
                        panel = "none";
                        slider_dragging = false;

                        if (room != rm_menu)
                        {
                            zv_room_change(rm_menu);
                            exit;
                        }
                    }

                    break;
                }
            }

            // Закрываем настройки нажатием вне панели.
            if (panel == "settings")
            {
                if (!point_in_rectangle(
                    mx, my,
                    settings_x, settings_y_top,
                    settings_x + settings_w,
                    settings_y_top + settings_h
                ))
                {
                    panel = "none";
                    slider_dragging = false;
                }
            }
        }
    }

    // Перетаскивание ползунка.
    if (slider_dragging)
    {
        if (mouse_check_button(mb_left))
        {
            global.volume = clamp(
                (mx - slider_left) / (slider_right - slider_left),
                0,
                1
            );

            audio_master_gain(global.volume);
        }
        else
        {
            slider_dragging = false;
        }
    }
}
// Магазин.
else if (panel == "store")
{
    if (clicked)
    {
        // Нажатие вне панели закрывает магазин.
        if (!point_in_rectangle(
            mx, my,
            store_x, store_y,
            store_x + store_w,
            store_y + store_h
        ))
        {
            panel = "none";
            notice_time = 0;
        }
        else
        {
            // Проверяем три строки товаров.
            for (var i = 0; i < 3; i++)
            {
                if (point_in_rectangle(
                    mx, my,
food_row_x, food_row_ys[i],
                    food_row_x + food_row_w,
                    food_row_ys[i] + food_row_h
                ))
                {
                    // Лимит общий для всех блюд.
                    if (global.food_bought_today >= 3)
                    {
                        notice = "Daily purchase limit reached.";
                    }
                    else if (global.money < food_prices[i])
                    {
                        notice = "Not enough currency";
                    }
                    else
                    {
                        // Оплачиваем еду.
                        zv_money(-food_prices[i]);

                        // Восстанавливаем HP, максимум до 100.
                        zv_stats(food_healing[i], 0);

                        // Учитываем покупку.
                        global.food_bought_today += 1;

                        notice = "Food purchased.";
                    }

                    // Сообщение видно две секунды.
                    notice_time = 2;
                    break;
                }
            }
        }
    }
}
// Главное меню, когда панели закрыты.
else if (room == rm_menu)
{
    if (clicked)
    {
        if(point_in_rectangle(mx,my,button_x,achievements_y,button_x+sprite_get_width(spr_menu_achivments)*menu_button_scale,achievements_y+sprite_get_height(spr_menu_achivments)*menu_button_scale)) {
            panel="achievements";ach_scroll=0;zv_sfx(snd_buttons);exit;
        }
        zv_sfx(snd_buttons);
        if (point_in_rectangle(
            mx, my,
            button_x, start_y,
            button_x + sprite_get_width(spr_menu_start)*menu_button_scale,
            start_y + sprite_get_height(spr_menu_start)*menu_button_scale
        ))
        {
            panel = "start_choice";
                        menu_choice=0;
            exit;
        }
        else if (point_in_rectangle(
            mx, my,
            button_x, rules_y,
            button_x + sprite_get_width(spr_menu_rules)*menu_button_scale,
            rules_y + sprite_get_height(spr_menu_rules)*menu_button_scale
        ))
        {
            rules_return = "none";
            panel = "rules";
        }
        else if (point_in_rectangle(
            mx, my,
            button_x, settings_y,
            button_x + sprite_get_width(spr_menu_settings)*menu_button_scale,
            settings_y + sprite_get_height(spr_menu_settings)*menu_button_scale
        ))
        {
            slider_dragging = false;
            panel = "settings";
        }
    }
}
// Значки в комнате героя.
else if (room == rm_home||  room == rm_street || room == rm_gacha)
{
    if (clicked)
    {
        // Значок настроек.
        if (point_in_rectangle(
            mx, my,
            settings_icon_x, icons_y,
            settings_icon_x + icon_size,
            icons_y + icon_size
        ))
        {
            slider_dragging = false;
            panel = "settings";
        }
        // Значок магазина.
        else if (!dialogue_settings && point_in_rectangle(
            mx, my,
            store_icon_x, icons_y,
            store_icon_x + icon_size,
            icons_y + icon_size
        ))
        {
            notice_time = 0;
            panel = "store";
        }
    }
}
// В главном меню кнопки работают независимо от этой блокировки.
if (room != rm_menu)
{
    if (global.input_locked) exit;
}
