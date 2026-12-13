// Общие эффекты диалогов и просмотр коллекции. Все размеры — в игровых пикселях.
function zv_type_create() {
    // Можно изменить скорость: число символов в секунду.
    return {text:"", count:0, wait:0, speed:40, lines:[], line_height:12};
}
function zv_type_prepare(_state,_text,_width,_scale=1) {
    _state.text=_text; _state.count=0; _state.wait=1/max(1,_state.speed); _state.lines=[];
    var old_font=draw_get_font(); draw_set_font(fnt_pixel);
    _state.line_height=max(1,string_height("M\nM")-string_height("M"));
    var limit=_width/_scale;
    var size=string_length(_text);
    var first=1; var pos=1; var space=0;
    // Разбиваем ПОЛНУЮ страницу заранее: появление букв не меняет переносы.
    while(pos<=size) {
        var ch=string_char_at(_text,pos);
        if(ch=="\n" || ch=="\r") {
            array_push(_state.lines,{text:string_copy(_text,first,pos-first),first:first});
            if(ch=="\r" && string_char_at(_text,pos+1)=="\n") pos++;
            pos++;first=pos;space=0;continue;
        }
        if(pos>first && string_width(string_copy(_text,first,pos-first+1))>limit) {
            var at_space=(ch==" " || ch=="\t");
            var next=at_space ? pos+1 : (space>=first ? space+1 : pos);
            var last=at_space ? pos-1 : (space>=first ? space-1 : pos-1);
            array_push(_state.lines,{text:string_copy(_text,first,last-first+1),first:first});
            first=next;pos=next;space=0;continue;
        }
        if(ch==" " || ch=="\t") space=pos;
        pos++;
    }
    array_push(_state.lines,{text:string_copy(_text,first,size-first+1),first:first});
    draw_set_font(old_font);
}
function zv_type_done(_state) { return _state.count>=string_length(_state.text); }
function zv_type_show_all(_state) { _state.count=string_length(_state.text); _state.wait=0; }
function zv_type_tick(_state,_dt) {
    var remaining=clamp(_dt,0,0.1);
    while(remaining>0 && !zv_type_done(_state)) {
        if(_state.wait>remaining) { _state.wait-=remaining;break; }
        remaining-=_state.wait;
        _state.count++;
        var ch=string_char_at(_state.text,_state.count);
        _state.wait=1/max(1,_state.speed);
        if(ch=="," || ch==":" || ch==";") _state.wait+=0.08;
        if(ch=="." || ch=="!" || ch=="?") _state.wait+=0.16;
    }
}
// Возвращает true, если нажатие только раскрыло текст. Дальше его не передаём.
function zv_type_reveal_press(_state,_pressed) {
    if(_pressed && !zv_type_done(_state)) {zv_type_show_all(_state);return true;}
    return false;
}
function zv_type_draw(_state,_x,_y,_scale=1,_center=false) {
    var old_h=draw_get_halign();var old_v=draw_get_valign();
    draw_set_halign(fa_left);draw_set_valign(fa_top);
    for(var i=0;i<array_length(_state.lines);i++) {
        var line=_state.lines[i];
        var shown_count=clamp(_state.count-line.first+1,0,string_length(line.text));
        if(shown_count<=0) continue;
        // Центр определяется по полной строке, а не по числу видимых букв.
        var px=_center ? _x-string_width(line.text)*_scale/2 : _x;
        draw_text_transformed(px,_y+i*_state.line_height*_scale,
            string_copy(line.text,1,shown_count),_scale,_scale,0);
    }
    draw_set_halign(old_h);draw_set_valign(old_v);
}
function zv_type_hint(_state,_next="Space / Enter: Next") {
    return zv_type_done(_state) ? _next : "Space / Enter: Show all";
}

function zv_figure_rarity(_item) {
    if(_item>=12) return "Legendary";
    if(_item>=8) return "Rare";
    if(_item>=3) return "Common";
    return "Trash";
}
// Одна отрисовка для настоящей награды и бесплатного просмотра с полки.
function zv_figure_reveal_draw(_item,_rarity,_time,_show_glow=true) {
    var gui_w=display_get_gui_width();var gui_h=display_get_gui_height();
    draw_set_color(c_black);draw_set_alpha(0.8);draw_rectangle(0,0,gui_w,gui_h,false);
    draw_set_alpha(1);draw_set_color(c_white);draw_set_font(fnt_pixel);
    draw_set_halign(fa_center);draw_set_valign(fa_middle);
    var spr=global.gacha_catalog.sprites[_item];
    var scale=min(128/sprite_get_width(spr),128/sprite_get_height(spr));
    var px=gui_w/2-sprite_get_width(spr)*scale/2;
    var py=gui_h/2-sprite_get_height(spr)*scale/2;
    var fade=min(1,_time/0.3);
    var glow=make_color_rgb(145,145,145);
    if(_rarity=="Common" || _rarity=="Ordinary") glow=make_color_rgb(85,190,255);
    if(_rarity=="Rare") glow=make_color_rgb(175,85,235);
    if(_rarity=="Legendary") glow=make_color_rgb(255,205,60);
    // Показываем подсветку только там, где она нужна.
if (_show_glow) {
    draw_set_color(glow);
    draw_set_alpha(0.25 * fade);
    draw_circle(gui_w / 2, gui_h / 2, 72, false);
}
    draw_set_alpha(1);draw_set_color(c_white);
    draw_sprite_ext(spr,0,px+sprite_get_xoffset(spr)*scale,py+sprite_get_yoffset(spr)*scale,
        scale,scale,0,c_white,fade);
    var name=global.gacha_catalog.names[_item];
    var name_scale=min(1.2,(gui_w-24)/max(1,string_width(name)));
    draw_text_transformed(gui_w/2,gui_h-24,name,name_scale,name_scale,0);
    draw_set_color(c_white);draw_set_alpha(1);draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_font(-1);
}
function zv_figure_view_active() {
    var ui=instance_find(obj_ui,0);
    return ui!=noone && variable_instance_exists(ui,"figure_view_id") && ui.figure_view_id>=0;
}
// Координаты переводятся обратно в спрайт: учитываем Origin, масштаб и поворот.
function zv_shelf_hit(_element,_mx,_my) {
    var lay=layer_get_element_layer(_element);
    if(!layer_get_visible(lay)) return false;
    var sx=layer_sprite_get_xscale(_element);var sy=layer_sprite_get_yscale(_element);
    if(sx==0 || sy==0) return false;
    var dx=_mx-layer_sprite_get_x(_element)-layer_get_x(lay);
    var dy=_my-layer_sprite_get_y(_element)-layer_get_y(lay);
    var angle=layer_sprite_get_angle(_element);
    var spr=layer_sprite_get_sprite(_element);
    var px=(dx*dcos(angle)-dy*dsin(angle))/sx+sprite_get_xoffset(spr);
    var py=(dx*dsin(angle)+dy*dcos(angle))/sy+sprite_get_yoffset(spr);
    return point_in_rectangle(px,py,sprite_get_bbox_left(spr),sprite_get_bbox_top(spr),
        sprite_get_bbox_right(spr)+1,sprite_get_bbox_bottom(spr)+1);
}
