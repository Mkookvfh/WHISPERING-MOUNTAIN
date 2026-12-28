#ifndef SCENE_TIME_H
#define SCENE_TIME_H

typedef enum {
    SCENE_WEATHER_CLEAR = 0,
    SCENE_WEATHER_CLOUDY,
    SCENE_WEATHER_MIST,
    SCENE_WEATHER_RAIN
} SceneWeather;

void scene_time_init(void);
void scene_time_advance(void);
void scene_time_update(unsigned int frame_tick);
float scene_time_daylight(void);
SceneWeather scene_time_weather(void);
unsigned long long scene_time_color(int r, int g, int b);

#endif
