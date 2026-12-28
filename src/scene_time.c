#include <gsKit.h>
#include "scene_time.h"

#define DAY_LENGTH_FRAMES 18000.0f

typedef enum {
    MOOD_HOPE = 0,
    MOOD_CHEERFUL,
    MOOD_TRANQUILITY,
    MOOD_SOLITUDE,
    MOOD_MYSTERIOUS
} SceneMood;

static float timeOfDay = 0.28f;
static SceneMood currentMood = MOOD_CHEERFUL;
static SceneWeather currentWeather = SCENE_WEATHER_CLEAR;
static unsigned int weatherDay = 0;

static int clamp_channel(float value)
{
    if (value < 0.0f) return 0;
    if (value > 255.0f) return 255;
    return (int)value;
}

static unsigned long long rgba(int r, int g, int b)
{
    return GS_SETREG_RGBAQ(r, g, b, 0x80, 0);
}

void scene_time_init(void)
{
    timeOfDay = 0.28f;
    currentMood = MOOD_CHEERFUL;
    currentWeather = SCENE_WEATHER_CLEAR;
    weatherDay = 0;
}

void scene_time_advance(void)
{
    timeOfDay += 1.0f / DAY_LENGTH_FRAMES;
    if (timeOfDay >= 1.0f)
        timeOfDay -= 1.0f;
}

float scene_time_daylight(void)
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

static void update_mood(void)
{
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

static void update_weather(unsigned int frame_tick)
{
    unsigned int day = frame_tick / (unsigned int)DAY_LENGTH_FRAMES;
    if (day == weatherDay)
        return;

    weatherDay = day;
    switch (day % 8U) {
    case 1U:
    case 5U:
        currentWeather = SCENE_WEATHER_CLOUDY;
        break;
    case 2U:
    case 6U:
        currentWeather = SCENE_WEATHER_MIST;
        break;
    case 3U:
        currentWeather = SCENE_WEATHER_RAIN;
        break;
    default:
        currentWeather = SCENE_WEATHER_CLEAR;
        break;
    }
}

void scene_time_update(unsigned int frame_tick)
{
    update_mood();
    update_weather(frame_tick);
}

SceneWeather scene_time_weather(void)
{
    return currentWeather;
}

unsigned long long scene_time_color(int r, int g, int b)
{
    float light = scene_time_daylight();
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

    return rgba(
        clamp_channel(((float)r * (1.0f - tintAmount) +
                       tintR * tintAmount) * factor),
        clamp_channel(((float)g * (1.0f - tintAmount) +
                       tintG * tintAmount) * factor),
        clamp_channel(((float)b * (1.0f - tintAmount) +
                       tintB * tintAmount) * factor));
}
