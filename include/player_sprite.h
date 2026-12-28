#ifndef PLAYER_SPRITE_H
#define PLAYER_SPRITE_H

#include <gsKit.h>

int player_sprite_init(GSGLOBAL *gsGlobal);
int player_sprite_is_ready(void);
void player_sprite_draw(GSGLOBAL *gsGlobal, float x, float foot_y,
                        float scale, int frame, int direction_row);

#endif
