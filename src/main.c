#include <kernel.h>
#include <tamtypes.h>
#include <sifrpc.h>
#include <loadfile.h>
#include <gsKit.h>
#include <dmaKit.h>
#include <libpad.h>

#define SCREEN_W 640.0f
#define PAD_PORT 0
#define PAD_SLOT 0

static GSGLOBAL *gsGlobal;
static char padBuf[256] __attribute__((aligned(64)));
static struct padButtonStatus padButtons;
static int padReady = 0;

typedef struct {
    float y;
    float height;
    float speed;
} SceneBand;

typedef struct {
    float x;
    float y;
    float depth;
    float speed;
} Player;

static SceneBand bands[5] = {
    { 42.0f,  88.0f, 0.08f},
    {112.0f,  90.0f, 0.17f},
    {185.0f,  95.0f, 0.30f},
    {265.0f, 100.0f, 0.55f},
    {350.0f,  98.0f, 0.82f}
};

static Player player = {300.0f, 326.0f, 0.0f, 2.0f};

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

    if (!padReady)
        return;

    state = padGetState(PAD_PORT, PAD_SLOT);
    if (state != PAD_STATE_STABLE)
        return;

    if (padRead(PAD_PORT, PAD_SLOT, &padButtons) == 0)
        return;

    /* libpad button bits are active-low. */
    if (!(padButtons.btns & PAD_LEFT))  player.x -= player.speed;
    if (!(padButtons.btns & PAD_RIGHT)) player.x += player.speed;
    if (!(padButtons.btns & PAD_UP))    player.depth -= 1.0f;
    if (!(padButtons.btns & PAD_DOWN))  player.depth += 1.0f;

    /* Left-stick support with a dead zone around the centre value 128. */
    if (padButtons.ljoy_h < 96)  player.x -= player.speed;
    if (padButtons.ljoy_h > 160) player.x += player.speed;
    if (padButtons.ljoy_v < 96)  player.depth -= 1.0f;
    if (padButtons.ljoy_v > 160) player.depth += 1.0f;

    if (player.x < 24.0f) player.x = 24.0f;
    if (player.x > SCREEN_W - 24.0f) player.x = SCREEN_W - 24.0f;
    if (player.depth < -12.0f) player.depth = -12.0f;
    if (player.depth > 12.0f) player.depth = 12.0f;
}

static void draw_parallax_band(const SceneBand *band, float camera_x, u64 color)
{
    float width = SCREEN_W;
    float offset = camera_x * band->speed;
    float x = -offset;

    while (x > 0.0f) x -= width;
    while (x < SCREEN_W) {
        gsKit_prim_sprite(gsGlobal, x, band->y,
                          x + width + 1.0f, band->y + band->height,
                          0, color);
        x += width;
    }
}

static void draw_player(void)
{
    float foot_y = player.y + player.depth;
    u64 skin = GS_SETREG_RGBAQ(226, 190, 145, 0x80, 0);
    u64 coat = GS_SETREG_RGBAQ(67, 91, 82, 0x80, 0);
    u64 shadow = GS_SETREG_RGBAQ(20, 31, 29, 0x35, 0);

    /* Temporary paper-style silhouette; final sprite atlas is Phase 2. */
    gsKit_prim_sprite(gsGlobal, player.x - 13.0f, foot_y - 3.0f,
                      player.x + 13.0f, foot_y + 2.0f, 0, shadow);
    gsKit_prim_sprite(gsGlobal, player.x - 7.0f, foot_y - 42.0f,
                      player.x + 7.0f, foot_y - 25.0f, 0, skin);
    gsKit_prim_sprite(gsGlobal, player.x - 10.0f, foot_y - 27.0f,
                      player.x + 10.0f, foot_y - 7.0f, 0, coat);
    gsKit_prim_sprite(gsGlobal, player.x - 8.0f, foot_y - 7.0f,
                      player.x - 2.0f, foot_y, 0, skin);
    gsKit_prim_sprite(gsGlobal, player.x + 2.0f, foot_y - 7.0f,
                      player.x + 8.0f, foot_y, 0, skin);
}

static void render_scene(void)
{
    const u64 sky = GS_SETREG_RGBAQ(126, 174, 190, 0x80, 0);
    const u64 far_mountain = GS_SETREG_RGBAQ(100, 139, 142, 0x80, 0);
    const u64 middle_mountain = GS_SETREG_RGBAQ(72, 116, 103, 0x80, 0);
    const u64 forest = GS_SETREG_RGBAQ(42, 83, 65, 0x80, 0);
    const u64 foreground = GS_SETREG_RGBAQ(29, 61, 48, 0x80, 0);

    gsKit_clear(gsGlobal, sky);
    draw_parallax_band(&bands[1], player.x - 300.0f, far_mountain);
    draw_parallax_band(&bands[2], player.x - 300.0f, middle_mountain);
    draw_parallax_band(&bands[3], player.x - 300.0f, forest);
    draw_parallax_band(&bands[4], player.x - 300.0f, foreground);
    draw_player();

    /* Submit this frame; the next synchronization waits for GS completion. */
    gsKit_queue_exec(gsGlobal);
    gsKit_sync_flip(gsGlobal);
}

int main(int argc, char *argv[])
{
    (void)argc;
    (void)argv;

    sceSifInitRpc(0);

    /* Use the PS2's ROM controller modules on retail hardware. */
    SifLoadModule("rom0:XSIO2MAN", 0, NULL);
    SifLoadModule("rom0:XPADMAN", 0, NULL);

    dmaKit_init(D_CTRL_RELE_OFF, D_CTRL_MFD_OFF, D_CTRL_STS_UNSPEC,
                D_CTRL_STD_UNSPEC, D_CTRL_RCYC_8, 1 << DMA_CHANNEL_GIF);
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
    }

    return 0;
}
