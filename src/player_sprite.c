#include <string.h>
#include <gsKit.h>
#include "player_sprite.h"
#include "player_sprite_data.h"

#define PLAYER_FRAME_W 48
#define PLAYER_FRAME_H 64
#define PLAYER_TEXTURE_W 256
#define PLAYER_TEXTURE_H 64

static GSTEXTURE playerTexture;
static int playerTextureReady = 0;

int player_sprite_init(GSGLOBAL *gsGlobal)
{
#if PLAYER_SPRITE_AVAILABLE
    if (gsGlobal == 0)
        return 0;

    memset(&playerTexture, 0, sizeof(playerTexture));
    playerTexture.Width = PLAYER_TEXTURE_W;
    playerTexture.Height = PLAYER_TEXTURE_H;
    playerTexture.PSM = GS_PSM_CT32;
    playerTexture.Mem = (void *)player_sprite_pixels;
    playerTexture.Vram = gsKit_vram_alloc(
        gsGlobal,
        gsKit_texture_size(playerTexture.Width, playerTexture.Height,
                           playerTexture.PSM),
        GSKIT_ALLOC_USERBUFFER);
    playerTexture.Filter = GS_FILTER_NEAREST;
    playerTexture.Delayed = GS_SETTING_OFF;

    if (playerTexture.Vram == GSKIT_ALLOC_ERROR)
        return 0;

    gsKit_texture_upload(gsGlobal, &playerTexture);
    playerTextureReady = 1;
    return 1;
#else
    (void)gsGlobal;
    playerTextureReady = 0;
    return 0;
#endif
}

int player_sprite_is_ready(void)
{
    return playerTextureReady;
}

void player_sprite_draw(GSGLOBAL *gsGlobal, float x, float foot_y,
                        float scale, int frame, int facing_right)
{
#if PLAYER_SPRITE_AVAILABLE
    float u1;
    float u2;
    float x1;
    float x2;
    float y1;
    float y2;
    const u64 modulation = GS_SETREG_RGBAQ(0x80, 0x80, 0x80, 0x80, 0);

    if (!playerTextureReady || gsGlobal == 0)
        return;

    if (frame < 0) frame = 0;
    if (frame > 4) frame = 4;

    u1 = (float)(frame * PLAYER_FRAME_W);
    u2 = u1 + PLAYER_FRAME_W;
    if (!facing_right) {
        float swap = u1;
        u1 = u2;
        u2 = swap;
    }

    x1 = x - (PLAYER_FRAME_W * 0.5f * scale);
    x2 = x + (PLAYER_FRAME_W * 0.5f * scale);
    y1 = foot_y - (PLAYER_FRAME_H * scale);
    y2 = foot_y;

    gsKit_set_primalpha(gsGlobal, GS_BLEND_BACK2FRONT, 0);
    gsKit_prim_sprite_texture(gsGlobal, &playerTexture,
                              x1, y1, u1, 0.0f,
                              x2, y2, u2, PLAYER_FRAME_H,
                              2, modulation);
#else
    (void)gsGlobal;
    (void)x;
    (void)foot_y;
    (void)scale;
    (void)frame;
    (void)facing_right;
#endif
}
