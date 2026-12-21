#macro HP_MARK_STEPS 28
#macro HP_DRAIN_STEPS 56

function hp_init(_colour, _max_hp = 100) {
    hp_colour = _colour;
    hp_max = _max_hp;
    hp = hp_max;
    hp_from = hp;
    hp_target = hp;
    hp_timer = 0;
}

function hp_hit(_winning_cards, _losing_cards) {
    
    //Carta alta, pareja, doble pareja, trío, escalera, color, full, póker, escalera color, real.
    static _values = [5, 10, 15, 26, 30, 40, 50, 60, 75, 100];
    
    var _winner = poker_evaluate(_winning_cards);
    var _loser = poker_evaluate(_losing_cards);
    
    //Si los dos tienen la misma mano quitar solo 10 de daño al de la carta más baja
    var _damage = (_winner == _loser) ? 5 : _values[_winner] - _values[_loser];
    
    hp_from = hp;
    hp_target = max(0, hp - _damage);
    hp_timer = 0;
}

function hp_step() {
    if (hp == hp_target) return;
    hp_timer++;
    if (hp_timer <= HP_MARK_STEPS) return;

    var _t = min(1, (hp_timer - HP_MARK_STEPS) / HP_DRAIN_STEPS);
    hp = lerp(hp_from, hp_target, _t * _t * (3 - 2 * _t));
}

function hp_draw(_y) {
    var _hit = hp > hp_target;
    var _x = round(room_width * 0.425) - 114;
    if (_hit && hp_timer < 8) _x += (hp_timer mod 2 == 0) ? 2 : -2;
    var _end = _x + round(160 * hp / hp_max);
    var _safe = _x + round(160 * hp_target / hp_max);
    var _orange = #FF992F;
    var _old_colour = draw_get_colour();
    var _old_alpha = draw_get_alpha();
    var _old_font = draw_get_font();
    var _old_h = draw_get_halign();
    var _old_v = draw_get_valign();
    
    draw_set_colour(#111329);
    draw_rectangle(_x - 6, _y - 12, _x + 234, _y + 14, false);
    draw_set_colour(#E7E4FF);
    draw_rectangle(_x - 5, _y - 11, _x + 233, _y + 11, false);
    draw_set_colour(#292945);
    draw_rectangle(_x - 3, _y - 9, _x + 231, _y + 9, false);
    if (_safe > _x) {
        draw_set_colour(hp_colour);
        draw_rectangle(_x, _y - 5, _safe, _y + 5, false);
    }
    if (_end > _safe) {
        draw_set_colour(merge_colour(hp_colour, _orange, min(1, hp_timer / HP_MARK_STEPS)));
        draw_rectangle(_safe, _y - 5, _end, _y + 5, false);
    }
    if (_end > _x) {
        draw_set_alpha(0.35 * _old_alpha);
        draw_set_colour(c_white);
        draw_rectangle(_x, _y - 5, _end, _y - 3, false);
        draw_set_alpha(_old_alpha);
    }
    draw_set_colour(#292945);
    for (var i = 1; i < 4; i++) draw_rectangle(_x + i * 40, _y - 5, _x + i * 40 + 1, _y + 5, false);

    draw_set_font(fnt_card);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(c_white);
    draw_text(_x + 196, _y, string(ceil(hp)) + "/" + string(hp_max));
    if (_hit) {
        draw_set_colour(_orange);
        draw_text(_x + 255, _y - 2 - min(4, hp_timer div 6), "-" + string(hp_from - hp_target));
    }
    draw_set_font(_old_font);
    draw_set_halign(_old_h);
    draw_set_valign(_old_v);
    draw_set_colour(_old_colour);
}
