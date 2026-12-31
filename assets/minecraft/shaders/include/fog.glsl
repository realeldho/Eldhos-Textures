#version 330

layout(std140) uniform Fog {
    vec4 FogColor;
    float FogEnvironmentalStart;
    float FogEnvironmentalEnd;
    float FogRenderDistanceStart;
    float FogRenderDistanceEnd;
    float FogSkyEnd;
    float FogCloudsEnd;
};

// Darkness uses 75% start distance, with matching sky and cloud end.
// Preserve the separate immersion and blindness distance curves.
bool sunny_special_medium() {
    bool shared = abs(FogCloudsEnd-FogSkyEnd) < 0.001;
    bool immersed = shared && abs(FogSkyEnd-FogEnvironmentalEnd) < 0.001
                    && FogEnvironmentalEnd <= 64.001 && FogEnvironmentalStart <= 2.0;
    bool blind = shared && abs(FogSkyEnd-0.8*FogEnvironmentalEnd) < 0.001
                && abs(FogEnvironmentalStart-0.25*FogEnvironmentalEnd) < 0.001;
    return immersed || blind;
}

float linear_fog_value(float d, float start, float end) {
    if (!sunny_special_medium()) return 0.0;
    return clamp((d-start)/max(0.0001,end-start),0.0,1.0);
}

float total_fog_value(float sphere, float cylinder, float nearEnv, float farEnv, float nearView, float farView) {
    if (!sunny_special_medium()) return 0.0;
    return clamp((sphere-nearEnv)/max(0.0001,farEnv-nearEnv),0.0,1.0);
}

vec4 apply_fog(vec4 color, float sphere, float cylinder, float nearEnv, float farEnv, float nearView, float farView, vec4 tint) {
    float f = total_fog_value(sphere, cylinder, nearEnv, farEnv, nearView, farView);
    return vec4(mix(color.rgb, tint.rgb, f*tint.a), color.a);
}

float fog_spherical_distance(vec3 pos) {
    return length(pos);
}

float fog_cylindrical_distance(vec3 pos) {
    float distXZ = length(pos.xz);
    float distY = abs(pos.y);
    return max(distXZ, distY);
}
