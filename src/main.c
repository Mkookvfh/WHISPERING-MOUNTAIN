#include <kernel.h>
#include <tamtypes.h>
#include <sifrpc.h>
#include <loadfile.h>
#include <gsKit.h>
#include <dmaKit.h>
#include <libpad.h>

#define SCREEN_W 640.0f
#define SCREEN_H 448.0f
#define PAD_PORT 0
#define PAD_SLOT 0
#define WORLD_W 1800.0f
#define DEPTH_MIN 0.0f
#define DEPTH_MAX 1.0f

static GSGLOBAL *gsGlobal;
static char padBuf[256] __attribute__((aligned(64)));
static struct padButtonStatus padButtons;
static int padReady = 0;
static unsigned int frameTick = 0;

typedef struct {
    float worldX;
    float depth;
    float speed;
} Player;

static Player player = {300.0f, 0.62f, 2.0f};
static float cameraX = 0.0f;

static u64 rgb(int r, int g, int b)
{
    return GS_SETREG_RGBAQ(r, g, b, 0x80, 0);
}

static void init_controller(void)
{
    s32 result;
    padInit(0);
    result = padPortOpen(PAD_PORT, PAD_SLOT, padBuf);
    padReady = (result != 0);
}

static void read_controller(void)
{
    int state;
    float moveX = 0.0f;
    float moveDepth = 0.0f;

    if (!padReady)
        return;

    state = padGetState(PAD_PORT, PAD_SLOT);
    if (state != PAD_STATE_STABLE)
        return;
    if (padRead(PAD_PORT, PAD_SLOT, &padButtons) == 0)
        return;

    if (!(padButtons.btns & PAD_LEFT))  moveX -= player.speed;
    if (!(padButtons.btns & PAD_RIGHT)) moveX += player.speed;
    if (!(padButtons.btns & PAD_UP))    moveDepth -= 0.012f;
    if (!(padButtons.btns & PAD_DOWN))  moveDepth += 0.012f;

    if (padButtons.ljoy_h < 96)  moveX -= player.speed;
    if (padButtons.ljoy_h > 160) moveX += player.speed;
    if (padButtons.ljoy_v < 96)  moveDepth -= 0.012f;
    if (padButtons.ljoy_v > 160) moveDepth += 0.012f;

    player.worldX += moveX;
    player.depth += moveDepth;
    if (player.worldX < 24.0f) player.worldX = 24.0f;
    if (player.worldX > WORLD_W - 24.0f) player.worldX = WORLD_W - 24.0f;
    if (player.depth < DEPTH_MIN) player.depth = DEPTH_MIN;
    if (player.depth > DEPTH_MAX) player.depth = DEPTH_MAX;

    cameraX = player.worldX - 320.0f;
    if (cameraX < 0.0f) cameraX = 0.0f;
    if (cameraX > WORLD_W - SCREEN_W) cameraX = WORLD_W - SCREEN_W;
}

static void rect(float x, float y, float w, float h, u64 color)
{
    gsKit_prim_sprite(gsGlobal, x, y, x + w, y + h, 0, color);
}

static void triangle(float x1, float y1, float x2, float y2,
                     float x3, float y3, u64 color)
{
    gsKit_prim_triangle(gsGlobal, x1, y1, x2, y2, x3, y3, 0, color);
}

static void draw_cloud(float x, float y, float scale)
{
    u64 cloud = rgb(211, 226, 218);
    rect(x, y + 5.0f * scale, 44.0f * scale, 10.0f * scale, cloud);
    rect(x + 9.0f * scale, y, 20.0f * scale, 13.0f * scale, cloud);
    rect(x + 27.0f * scale, y + 3.0f * scale, 18.0f * scale, 11.0f * scale, cloud);
}

static void draw_mountains(float parallax, float baseY, float spacing,
                           float peakH, u64 color, float phase)
{
    int i;
    for (i = -2; i < 12; ++i) {
        float wx = (float)i * spacing + phase;
        float x = wx - cameraX * parallax;
        triangle(x, baseY, x + spacing * 0.52f, baseY - peakH,
                 x + spacing, baseY, color);
    }
}

static void draw_tree(float x, float groundY, float scale, int variant)
{
    u64 trunk = rgb(91, 70, 53);
    u64 leafA = variant ? rgb(48, 93, 72) : rgb(57, 108, 79);
    u64 leafB = variant ? rgb(65, 111, 82) : rgb(72, 126, 88);
    rect(x - 3.0f * scale, groundY - 27.0f * scale,
         6.0f * scale, 29.0f * scale, trunk);
    triangle(x - 19.0f * scale, groundY - 18.0f * scale,
             x, groundY - 66.0f * scale,
             x + 19.0f * scale, groundY - 18.0f * scale, leafA);
    triangle(x - 15.0f * scale, groundY - 37.0f * scale,
             x, groundY - 79.0f * scale,
             x + 15.0f * scale, groundY - 37.0f * scale, leafB);
}

static void draw_forest_layer(float parallax, float groundY, float scale)
{
    int i;
    for (i = -2; i < 18; ++i) {
        float wx = (float)i * 72.0f + 20.0f;
        float x = wx - cameraX * parallax;
        draw_tree(x, groundY, scale, i & 1);
    }
}

static void draw_lake(void)
{
    u64 water = rgb(88, 151, 157);
    u64 waterLight = rgb(139, 190, 181);
    u64 shore = rgb(151, 157, 112);
    float shift = cameraX * 0.28f;

    rect(0.0f, 258.0f, SCREEN_W, 72.0f, water);
    rect(0.0f, 258.0f, SCREEN_W, 3.0f, shore);
    rect(54.0f - shift * 0.35f, 278.0f, 74.0f, 2.0f, waterLight);
    rect(238.0f - shift * 0.35f, 297.0f, 48.0f, 2.0f, waterLight);
    rect(438.0f - shift * 0.35f, 270.0f, 90.0f, 2.0f, waterLight);
    rect(560.0f - shift * 0.35f, 311.0f, 38.0f, 2.0f, waterLight);
}

static void draw_cabin(void)
{
    float x = 455.0f - cameraX * 0.82f;
    u64 wall = rgb(139, 103, 72);
    u64 roof = rgb(89, 72, 60);
    u64 door = rgb(75, 62, 48);
    u64 window = rgb(224, 190, 117);

    rect(x, 260.0f, 82.0f, 48.0f, wall);
    triangle(x - 8.0f, 262.0f, x + 41.0f, 222.0f,
             x + 90.0f, 262.0f, roof);
    rect(x + 13.0f, 278.0f, 18.0f, 30.0f, door);
    rect(x + 51.0f, 274.0f, 18.0f, 15.0f, window);
}

static void draw_player(void)
{
    float footY = 296.0f + player.depth * 88.0f;
    float screenX = player.worldX - cameraX;
    float bob = ((frameTick / 8U) & 1U) ? 1.5f : 0.0f;
    float legSwing = ((frameTick / 6U) & 1U) ? 4.0f : -4.0f;
    u64 skin = rgb(229, 190, 147);
    u64 hair = rgb(67, 54, 43);
    u64 coat = rgb(65, 91, 80);
    u64 pants = rgb(61, 67, 68);
    u64 shadow = rgb(52, 72, 61);

    /* Depth lane: the whole paper-doll scales gently with its lane position. */
    float scale = 0.88f + player.depth * 0.18f;
    float half = 1.0f / scale;

    rect(screenX - 13.0f * scale, footY - 2.0f,
         26.0f * scale, 4.0f, shadow);
    /* Legs alternate to suggest a simple walk cycle. */
    rect(screenX - 7.0f * scale, footY - 17.0f * scale,
         5.0f * scale, (14.0f + legSwing * half) * scale, pants);
    rect(screenX + 2.0f * scale, footY - 17.0f * scale,
         5.0f * scale, (14.0f - legSwing * half) * scale, pants);
    rect(screenX - 10.0f * scale, footY - 36.0f * scale - bob,
         20.0f * scale, 21.0f * scale, coat);
    rect(screenX - 7.0f * scale, footY - 49.0f * scale - bob,
         14.0f * scale, 13.0f * scale, skin);
    rect(screenX - 8.0f * scale, footY - 52.0f * scale - bob,
         16.0f * scale, 6.0f * scale, hair);
    rect(screenX - 12.0f * scale, footY - 34.0f * scale - bob,
         5.0f * scale, 15.0f * scale, coat);
    rect(screenX + 7.0f * scale, footY - 34.0f * scale - bob,
         5.0f * scale, 15.0f * scale, coat);
}

static void render_scene(void)
{
    u64 sky = rgb(137, 183, 190);
    u64 farMountain = rgb(139, 171, 164);
    u64 middleMountain = rgb(94, 139, 119);
    u64 nearMountain = rgb(67, 111, 86);
    u64 meadow = rgb(104, 139, 87);
    u64 foreground = rgb(48, 88, 61);

    gsKit_clear(gsGlobal, sky);

    /* Distant sky details and mountains move at different camera speeds. */
    draw_cloud(72.0f - cameraX * 0.08f, 65.0f, 1.0f);
    draw_cloud(390.0f - cameraX * 0.08f, 91.0f, 0.72f);
    draw_mountains(0.10f, 250.0f, 190.0f, 112.0f,
                   farMountain, 15.0f);
    draw_mountains(0.22f, 260.0f, 160.0f, 91.0f,
                   middleMountain, 78.0f);
    draw_mountains(0.38f, 270.0f, 135.0f, 62.0f,
                   nearMountain, 34.0f);

    draw_lake();
    draw_cabin();
    draw_forest_layer(0.55f, 306.0f, 0.70f);

    rect(0.0f, 330.0f, SCREEN_W, 118.0f, meadow);
    /* Walking lane is a soft grassy foreground with small grass strokes. */
    draw_forest_layer(0.88f, 354.0f, 0.42f);
    rect(0.0f, 392.0f, SCREEN_W, 56.0f, foreground);

    {
        int i;
        u64 grass = rgb(143, 164, 102);
        for (i = 0; i < 22; ++i) {
            float x = (float)i * 34.0f - cameraX * 0.92f;
            gsKit_prim_line(gsGlobal, x, 392.0f, x - 3.0f, 382.0f, 0, grass);
            gsKit_prim_line(gsGlobal, x + 2.0f, 392.0f, x + 5.0f, 384.0f, 0, grass);
        }
    }

    draw_player();
    gsKit_queue_exec(gsGlobal);
    gsKit_sync_flip(gsGlobal);
}

int main(int argc, char *argv[])
{
    (void)argc;
    (void)argv;

    sceSifInitRpc(0);
    SifLoadModule("rom0:XSIO2MAN", 0, NULL);
    SifLoadModule("rom0:XPADMAN", 0, NULL);

    dmaKit_init(D_CTRL_RELE_OFF, D_CTRL_MFD_OFF, D_CTRL_STS_UNSPEC,
                D_CTRL_STD_OFF, D_CTRL_RCYC_8, 1 << DMA_CHANNEL_GIF);
    dmaKit_chan_init(DMA_CHANNEL_GIF);

    gsGlobal = gsKit_init_global();
    if (gsGlobal == 0)
        return 1;

    gsGlobal->Mode = GS_MODE_NTSC;
    gsGlobal->Width = 640;
    gsGlobal->Height = 448;
    gsGlobal->PSM = GS_PSM_CT32;
    gsKit_init_screen(gsGlobal);
    gsKit_mode_switch(gsGlobal, GS_ONESHOT);

    init_controller();

    while (1) {
        read_controller();
        render_scene();
        ++frameTick;
    }

    return 0;
}
