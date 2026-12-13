if (room != rm_home) exit;

// Обновляем видимость по состоянию коллекции.
for (var item = 0; item < 14; item++)
{
    var element = shelf_elements[item];

    // Если эта мини-фигурка размещена в комнате.
    if (element != -1)
    {
        if (global.collection[item])
        {
            // Получена — показываем.
            layer_sprite_alpha(element, 1);
        }
        else
        {
            // Пока не получена — скрываем.
            layer_sprite_alpha(element, 0);
        }
    }
}
// Нажать можно только на уже полученную видимую фигурку, когда нет другого окна.
if(global.input_locked || zv_room_transition_active() || zv_onboarding_active()) exit;
var ui=instance_find(obj_ui,0);
if(ui==noone || ui.panel!="none" || ui.figure_view_id>=0 || ui.figure_view_click_blocked) exit;
if(!mouse_check_button_pressed(mb_left)) exit;
// Не перехватываем нажатия на значки интерфейса.
var gx=device_mouse_x_to_gui(0);var gy=device_mouse_y_to_gui(0);
if(point_in_rectangle(gx,gy,ui.settings_icon_x,ui.icons_y,
    ui.settings_icon_x+ui.icon_size,ui.icons_y+ui.icon_size)
    || point_in_rectangle(gx,gy,ui.store_icon_x,ui.icons_y,
    ui.store_icon_x+ui.icon_size,ui.icons_y+ui.icon_size)) exit;
for(var item=13;item>=0;item--) {
    var element=shelf_elements[item];
    if(element==-1 || !global.collection[item]) continue;
    if(!zv_shelf_hit(element,mouse_x,mouse_y)) continue;
    ui.figure_view_id=item;ui.figure_view_time=0;
    global.input_locked=true;
    exit;
}
