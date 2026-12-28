#include <kernel.h>
#include <tamtypes.h>
#include <sifrpc.h>
#include <loadfile.h>
#include <gsKit.h>
#include <dmaKit.h>
#include <libpad.h>
#include "player_sprite.h"

#define SCREEN_W 640.0f
#define SCREEN_H 448.0f
#define PAD_PORT 0
#define PAD_SLOT 0
#define WORLD_W 1800.0f
#define CABIN_X 455.0f
#define CABIN_DOOR_X (CABIN_X + 22.0f)
#define CABIN_INTERACT_RANGE 40.0f
#define DEPTH_MIN 0.42f /* keeps the feet below the lake shore */
#define DEPTH_MAX 1.0f
#define DAY_LENGTH_FRAMES 18000.0f

static GSGLOBAL *gsGlobal;
static char padBuf[256] __attribute__((aligned(64)));
static struct padButtonStatus padButtons;
static int padReady = 0;
static int padModeRequested = 0;
static unsigned int frameTick = 0;
static u16 previousButtons = 0xFFFF;
static int insideCabin = 0;
static int facingRight = 1;
static int spriteDirection = 3;
static int walking = 0;
static float timeOfDay = 0.28f;

/* Automatic environment mood, driven by the existing day/night clock. */
typedef enum {
    MOOD_HOPE = 0,
    MOOD_CHEERFUL,
    MOOD_TRANQUILITY,
    MOOD_SOLITUDE,
    MOOD_MYSTERIOUS
} SceneMood;

static SceneMood currentMood = MOOD_CHEERFUL;

typedef enum {
    WEATHER_CLEAR = 0,
    WEATHER_CLOUDY,
    WEATHER_MIST,
    WEATHER_RAIN
} SceneWeather;

static SceneWeather currentWeather = WEATHER_CLEAR;
static unsigned int weatherDay = 0;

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

static int clamp_channel(float value)
{
    if (value < 0.0f) return 0;
    if (value > 255.0f) return 255;
    return (int)value;
}

static u64 mix_color(u64 unused, int r1, int g1, int b1,
                     int r2, int g2, int b2, float amount)
{
    (void)unused;
    if (amount < 0.0f) amount = 0.0f;
    if (amount > 1.0f) amount = 1.0f;
    return rgb(clamp_channel((float)r1 + ((float)r2 - r1) * amount),
               clamp_channel((float)g1 + ((float)g2 - g1) * amount),
               clamp_channel((float)b1 + ((float)b2 - b1) * amount));
}

static float daylight_level(void)
{
    float level;
    if (timeOfDay < 0.22f || timeOfDay > 0.78f)
        return 0.18f;
    if (timeOfDay < 0.50f)
        level = 0.18f + ((timeOfDay - 0.22f) / 0.28f) * 0.82f;
    else
        level = 0.18f + ((0.78f - timeOfDay) / 0.28f) * 0.82f;
    if (level < 0.18f) level = 0.18f;
    if (level > 1.0f) level = 1.0f;
    return level;
}

static void update_scene_mood(void)
{
    /* The same location changes mood as the day progresses. */
    if (timeOfDay >= 0.18f && timeOfDay < 0.27f)
        currentMood = MOOD_HOPE;
    else if (timeOfDay >= 0.27f && timeOfDay < 0.55f)
        currentMood = MOOD_CHEERFUL;
    else if (timeOfDay >= 0.55f && timeOfDay < 0.72f)
        currentMood = MOOD_TRANQUILITY;
    else if (timeOfDay >= 0.72f && timeOfDay < 0.86f)
        currentMood = MOOD_HOPE;
    else if (timeOfDay >= 0.86f && timeOfDay < 0.96f)
        currentMood = MOOD_SOLITUDE;
    else
        currentMood = MOOD_MYSTERIOUS;
}

static void update_weather(void)
{
    unsigned int day = frameTick / (unsigned int)DAY_LENGTH_FRAMES;
    if (day == weatherDay)
        return;

    weatherDay = day;
    /* A calm, repeatable weather calendar: mostly clear with occasional mist/rain. */
    switch (day % 8U) {
    case 1U:
    case 5U:
        currentWeather = WEATHER_CLOUDY;
        break;
    case 2U:
    case 6U:
        currentWeather = WEATHER_MIST;
        break;
    case 3U:
        currentWeather = WEATHER_RAIN;
        break;
    default:
        currentWeather = WEATHER_CLEAR;
        break;
    }
}

static u64 scene_color(int r, int g, int b)
{
    float light = daylight_level();
    float factor = 0.58f + light * 0.42f;
    float tintR = 0.0f, tintG = 0.0f, tintB = 0.0f;
    float tintAmount = 0.16f;

    switch (currentMood) {
    case MOOD_HOPE:
        tintR = 255.0f; tintG = 190.0f; tintB = 120.0f;
        break;
    case MOOD_CHEERFUL:
        tintR = 165.0f; tintG = 205.0f; tintB = 145.0f;
        break;
    case MOOD_TRANQUILITY:
        tintR = 225.0f; tintG = 177.0f; tintB = 132.0f;
        break;
    case MOOD_SOLITUDE:
        tintR = 105.0f; tintG = 133.0f; tintB = 151.0f;
        tintAmount = 0.22f;
        break;
    case MOOD_MYSTERIOUS:
    default:
        tintR = 91.0f; tintG = 116.0f; tintB = 163.0f;
        tintAmount = 0.25f;
        break;
    }

    return rgb(
        clamp_channel(((float)r * (1.0f - tintAmount) +
                       tintR * tintAmount) * factor),
        clamp_channel(((float)g * (1.0f - tintAmount) +
                       tintG * tintAmount) * factor),
        clamp_channel(((float)b * (1.0f - tintAmount) +
                       tintB * tintAmount) * factor));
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
    u16 pressed;
    float moveX = 0.0f;
    float moveDepth = 0.0f;

    walking = 0;
    if (!padReady)
        return;

    state = padGetState(PAD_PORT, PAD_SLOT);
    if (state != PAD_STATE_STABLE && state != PAD_STATE_FINDCTP1) {
        if (state == PAD_STATE_DISCONN)
            padModeRequested = 0;
        return;
    }
    if (!padModeRequested) {
        /* Switch a DualShock to analog mode once it is ready. */
        if (padInfoMode(PAD_PORT, PAD_SLOT, PAD_MODECURID, 0) != 0)
            padSetMainMode(PAD_PORT, PAD_SLOT,
                           PAD_MMODE_DUALSHOCK, PAD_MMODE_LOCK);
        padModeRequested = 1;
        return;
    }
    if (padRead(PAD_PORT, PAD_SLOT, &padButtons) == 0)
        return;

    pressed = (u16)(previousButtons & (u16)~padButtons.btns);
    previousButtons = padButtons.btns;

    if (insideCabin) {
        if (pressed & PAD_CIRCLE) {
            insideCabin = 0;
            player.worldX = CABIN_DOOR_X;
            player.depth = 0.62f;
        }
        return;
    }

    if (!(padButtons.btns & PAD_LEFT))  moveX -= player.speed;
    if (!(padButtons.btns & PAD_RIGHT)) moveX += player.speed;
    if (!(padButtons.btns & PAD_UP))    moveDepth -= 0.012f;
    if (!(padButtons.btns & PAD_DOWN))  moveDepth += 0.012f;

    /* Stick bytes are only valid in DualShock (analog) mode, ID 0x7. */
    if ((padButtons.mode >> 4) == 0x7) {
        if (padButtons.ljoy_h < 96)  moveX -= player.speed;
        if (padButtons.ljoy_h > 160) moveX += player.speed;
        if (padButtons.ljoy_v < 96)  moveDepth -= 0.012f;
        if (padButtons.ljoy_v > 160) moveDepth += 0.012f;
    }

    if (moveX < 0.0f) { facingRight = 0; spriteDirection = 2; }
    if (moveX > 0.0f) { facingRight = 1; spriteDirection = 3; }
    if (moveDepth < 0.0f) spriteDirection = 1;
    if (moveDepth > 0.0f) spriteDirection = 0;
    walking = (moveX != 0.0f || moveDepth != 0.0f);

    player.worldX += moveX;
    player.depth += moveDepth;
    if (player.worldX < 24.0f) player.worldX = 24.0f;
    if (player.worldX > WORLD_W - 24.0f) player.worldX = WORLD_W - 24.0f;
    if (player.depth < DEPTH_MIN) player.depth = DEPTH_MIN;
    if (player.depth > DEPTH_MAX) player.depth = DEPTH_MAX;

    cameraX = player.worldX - 320.0f;
    if (cameraX < 0.0f) cameraX = 0.0f;
    if (cameraX > WORLD_W - SCREEN_W) cameraX = WORLD_W - SCREEN_W;

    if ((pressed & PAD_CROSS) &&
        (player.worldX > CABIN_DOOR_X - CABIN_INTERACT_RANGE) &&
        (player.worldX < CABIN_DOOR_X + CABIN_INTERACT_RANGE)) {
        insideCabin = 1;
        walking = 0;
    }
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
    u64 cloud = scene_color(211, 226, 218);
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
    u64 trunk = scene_color(91, 70, 53);
    u64 leafA = variant ? scene_color(48, 93, 72) : scene_color(57, 108, 79);
    u64 leafB = variant ? scene_color(65, 111, 82) : scene_color(72, 126, 88);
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
    for (i = -2; i < 24; ++i) {
        float wx = (float)i * 72.0f + 20.0f;
        float x = wx - cameraX * parallax;
        draw_tree(x, groundY, scale, i & 1);
    }
}

static void draw_lake(void)
{
    u64 water = scene_color(88, 151, 157);
    u64 waterLight = scene_color(139, 190, 181);
    u64 shore = scene_color(151, 157, 112);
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
    float x = CABIN_X - cameraX;
    u64 wall = scene_color(139, 103, 72);
    u64 roof = scene_color(89, 72, 60);
    u64 door = scene_color(75, 62, 48);
    float night = 1.0f - daylight_level();
    u64 window = mix_color(0, 126, 117, 87, 255, 197, 104, night);

    rect(x, 260.0f, 82.0f, 48.0f, wall);
    triangle(x - 8.0f, 262.0f, x + 41.0f, 222.0f,
             x + 90.0f, 262.0f, roof);
    rect(x + 13.0f, 278.0f, 18.0f, 30.0f, door);
    rect(x + 51.0f, 274.0f, 18.0f, 15.0f, window);
    if (night > 0.45f)
        rect(x + 48.0f, 271.0f, 24.0f, 21.0f,
             mix_color(0, 70, 55, 31, 255, 178, 72, night));
}

static void draw_player_fallback(float screenX, float footY, float scale)
{
    float bob = walking && ((frameTick / 8U) & 1U) ? 1.5f : 0.0f;
    float legSwing = walking && ((frameTick / 6U) & 1U) ? 4.0f : -2.0f;
    u64 skin = scene_color(229, 190, 147);
    u64 hair = scene_color(67, 54, 43);
    u64 coat = scene_color(65, 91, 80);
    u64 pants = scene_color(61, 67, 68);
    u64 shadow = scene_color(52, 72, 61);
    float leftLeg = facingRight ? -7.0f : 2.0f;
    float rightLeg = facingRight ? 2.0f : -7.0f;
    float faceX = facingRight ? 5.0f : -8.0f;

    rect(screenX - 13.0f * scale, footY - 2.0f,
         26.0f * scale, 4.0f, shadow);
    rect(screenX + leftLeg * scale, footY - 17.0f * scale,
         5.0f * scale, (14.0f + legSwing) * scale, pants);
    rect(screenX + rightLeg * scale, footY - 17.0f * scale,
         5.0f * scale, (14.0f - legSwing) * scale, pants);
    rect(screenX - 10.0f * scale, footY - 36.0f * scale - bob,
         20.0f * scale, 21.0f * scale, coat);
    rect(screenX - 7.0f * scale, footY - 49.0f * scale - bob,
         14.0f * scale, 13.0f * scale, skin);
    rect(screenX - 8.0f * scale, footY - 52.0f * scale - bob,
         16.0f * scale, 6.0f * scale, hair);
    rect(screenX + faceX * scale, footY - 44.0f * scale - bob,
         2.0f * scale, 2.0f * scale, hair);
    rect(screenX - 12.0f * scale, footY - 34.0f * scale - bob,
         5.0f * scale, 15.0f * scale, coat);
    rect(screenX + 7.0f * scale, footY - 34.0f * scale - bob,
         5.0f * scale, 15.0f * scale, coat);
}

static void draw_player_visual(float screenX, float footY, float scale)
{
    int frame = walking ? (int)((frameTick / 7U) % 4U) : 0;
    if (player_sprite_is_ready())
        player_sprite_draw(gsGlobal, screenX, footY, scale, frame, spriteDirection);
    else
        draw_player_fallback(screenX, footY, scale);
}

static void draw_player(void)
{
    float footY = 296.0f + player.depth * 88.0f;
    float screenX = player.worldX - cameraX;
    float scale = 0.88f + player.depth * 0.18f;
    draw_player_visual(screenX, footY, scale);
}

static void draw_weather_effects(void)
{
    int i;
    unsigned int phase = frameTick / 3U;

    if (currentWeather == WEATHER_CLOUDY) {
        u64 cloud = scene_color(157, 169, 166);
        rect(0.0f, 0.0f, SCREEN_W, 112.0f, scene_color(105, 137, 145));
        draw_cloud((float)((phase + 110U) % 720U) - 80.0f, 48.0f, 1.25f);
        draw_cloud(640.0f - (float)((phase + 340U) % 720U), 72.0f, 1.05f);
        rect(0.0f, 108.0f, SCREEN_W, 3.0f, cloud);
    } else if (currentWeather == WEATHER_MIST) {
        u64 mistA = scene_color(183, 197, 185);
        u64 mistB = scene_color(166, 185, 178);
        /* Soft, broad bands suggest drifting fog without alpha blending. */
        rect((float)((phase + 350U) % 1070U) - 430.0f,
             226.0f, 430.0f, 15.0f, mistA);
        rect(640.0f - (float)((phase / 2U + 390U) % 1110U),
             278.0f, 470.0f, 19.0f, mistB);
        rect((float)((phase * 3U / 4U + 280U) % 1030U) - 390.0f,
             330.0f, 390.0f, 12.0f, mistA);
    } else if (currentWeather == WEATHER_RAIN) {
        u64 rain = scene_color(178, 205, 210);
        /* Dim the sky first so the streaks stay visible on top. */
        rect(0.0f, 0.0f, SCREEN_W, 74.0f, scene_color(92, 112, 119));
        for (i = 0; i < 34; ++i) {
            float x = (float)((i * 37 + (int)(phase * 5U)) % 680) - 20.0f;
            float y = (float)((i * 53 + (int)(phase * 9U)) % 420);
            gsKit_prim_line(gsGlobal, x, y, x - 5.0f, y + 13.0f,
                            0, rain);
        }
    }
}

static void draw_cabin_prompt(void)
{
    float distance = player.worldX - CABIN_DOOR_X;
    if (distance < 0.0f) distance = -distance;
    if (distance <= CABIN_INTERACT_RANGE) {
        /* Small controller-button prompt: press CROSS to enter. */
        rect(266.0f, 26.0f, 108.0f, 34.0f, rgb(35, 48, 43));
        rect(280.0f, 35.0f, 16.0f, 16.0f, rgb(225, 225, 202));
        rect(286.0f, 38.0f, 4.0f, 10.0f, rgb(65, 88, 75));
        rect(283.0f, 41.0f, 10.0f, 4.0f, rgb(65, 88, 75));
        rect(305.0f, 37.0f, 54.0f, 3.0f, rgb(218, 210, 182));
        rect(305.0f, 45.0f, 38.0f, 3.0f, rgb(170, 184, 159));
    }
}

static void draw_interior(void)
{
    u64 wall = rgb(132, 100, 75);
    u64 floor = rgb(91, 70, 54);
    u64 wood = rgb(75, 55, 43);
    u64 warm = rgb(246, 187, 104);

    gsKit_clear(gsGlobal, rgb(39, 48, 47));
    rect(0.0f, 0.0f, SCREEN_W, 352.0f, wall);
    rect(0.0f, 352.0f, SCREEN_W, 96.0f, floor);
    rect(0.0f, 344.0f, SCREEN_W, 8.0f, wood);
    /* Ceiling beams and timber wall details. */
    rect(0.0f, 34.0f, SCREEN_W, 12.0f, wood);
    rect(82.0f, 46.0f, 10.0f, 298.0f, wood);
    rect(548.0f, 46.0f, 10.0f, 298.0f, wood);
    /* Window with a quiet mountain view. */
    rect(430.0f, 94.0f, 132.0f, 112.0f, wood);
    rect(439.0f, 103.0f, 114.0f, 94.0f, rgb(86, 133, 137));
    triangle(439.0f, 178.0f, 485.0f, 122.0f, 531.0f, 178.0f,
             rgb(74, 111, 91));
    rect(493.0f, 103.0f, 5.0f, 94.0f, wood);
    rect(439.0f, 148.0f, 114.0f, 5.0f, wood);
    /* Bed, blanket and bedside table. */
    rect(112.0f, 278.0f, 172.0f, 24.0f, wood);
    rect(120.0f, 250.0f, 154.0f, 30.0f, rgb(185, 167, 133));
    rect(126.0f, 244.0f, 54.0f, 12.0f, rgb(220, 210, 181));
    rect(112.0f, 302.0f, 12.0f, 44.0f, wood);
    rect(270.0f, 302.0f, 12.0f, 44.0f, wood);
    rect(306.0f, 286.0f, 64.0f, 18.0f, wood);
    rect(312.0f, 304.0f, 8.0f, 36.0f, wood);
    rect(356.0f, 304.0f, 8.0f, 36.0f, wood);
    /* Fireplace and warm light. */
    rect(42.0f, 208.0f, 52.0f, 112.0f, wood);
    rect(50.0f, 222.0f, 36.0f, 72.0f, rgb(37, 34, 31));
    triangle(55.0f, 286.0f, 68.0f, 238.0f, 82.0f, 286.0f, warm);
    rect(34.0f, 320.0f, 68.0f, 8.0f, wood);
    /* Door and exit marker. */
    rect(514.0f, 250.0f, 74.0f, 102.0f, wood);
    rect(522.0f, 258.0f, 58.0f, 94.0f, rgb(105, 76, 54));
    rect(565.0f, 302.0f, 5.0f, 5.0f, warm);
    /* Character stands in the middle of the cabin. */
    draw_player_visual(390.0f, 390.0f, 1.08f);
    /* Circle-button exit prompt. */
    rect(266.0f, 26.0f, 108.0f, 34.0f, rgb(35, 48, 43));
    rect(280.0f, 35.0f, 16.0f, 16.0f, rgb(225, 225, 202));
    rect(284.0f, 39.0f, 8.0f, 8.0f, rgb(35, 48, 43));
    rect(305.0f, 37.0f, 54.0f, 3.0f, rgb(218, 210, 182));
    rect(305.0f, 45.0f, 38.0f, 3.0f, rgb(170, 184, 159));
}

static void render_scene(void)
{
    u64 sky = mix_color(0, 24, 39, 53, 137, 183, 190, daylight_level());
    u64 farMountain = scene_color(139, 171, 164);
    u64 middleMountain = scene_color(94, 139, 119);
    u64 nearMountain = scene_color(67, 111, 86);
    u64 meadow = scene_color(104, 139, 87);
    u64 foreground = scene_color(48, 88, 61);

    if (insideCabin) {
        draw_interior();
        gsKit_queue_exec(gsGlobal);
        gsKit_sync_flip(gsGlobal);
        return;
    }

    gsKit_clear(gsGlobal, sky);
    draw_cloud(72.0f - cameraX * 0.08f, 65.0f, 1.0f);
    draw_cloud(390.0f - cameraX * 0.08f, 91.0f, 0.72f);
    draw_mountains(0.10f, 250.0f, 190.0f, 112.0f,
                   farMountain, 15.0f);
    draw_mountains(0.22f, 260.0f, 160.0f, 91.0f,
                   middleMountain, 78.0f);
    draw_mountains(0.38f, 270.0f, 135.0f, 62.0f,
                   nearMountain, 34.0f);

    draw_lake();
    draw_forest_layer(0.55f, 306.0f, 0.70f);
    draw_cabin();
    rect(0.0f, 330.0f, SCREEN_W, 118.0f, meadow);
    draw_forest_layer(0.88f, 354.0f, 0.42f);
    rect(0.0f, 392.0f, SCREEN_W, 56.0f, foreground);

    {
        int i;
        u64 grass = scene_color(143, 164, 102);
        for (i = 0; i < 52; ++i) {
            float x = (float)i * 34.0f - cameraX * 0.92f;
            gsKit_prim_line(gsGlobal, x, 392.0f, x - 3.0f, 382.0f, 0, grass);
            gsKit_prim_line(gsGlobal, x + 2.0f, 392.0f, x + 5.0f, 384.0f, 0, grass);
        }
    }

    draw_weather_effects();
    draw_player();
    draw_cabin_prompt();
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
    gsGlobal->PrimAlphaEnable = GS_SETTING_ON;
    gsKit_init_screen(gsGlobal);
    gsKit_mode_switch(gsGlobal, GS_ONESHOT);

    (void)player_sprite_init(gsGlobal);
    init_controller();

    while (1) {
        read_controller();
        timeOfDay += 1.0f / DAY_LENGTH_FRAMES;
        if (timeOfDay >= 1.0f)
            timeOfDay -= 1.0f;
        update_scene_mood();
        update_weather();
        render_scene();
        ++frameTick;
    }

    return 0;
}
