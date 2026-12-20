#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform Params {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 pixelSize;
    float strength;
    int grainMode;
    int lamp;
    int liftShadows;
    vec2 lampCenter;
    int lightBar;
} p;

float grain(vec2 pixel) {
    vec3 hash = fract(vec3(pixel.xyx) * 0.1031);
    hash += dot(hash, hash.yzx + 33.33);
    return fract((hash.x + hash.y) * hash.z) - 0.5;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 pixel = uv * p.pixelSize;
    float density = 0.49;
    if (p.grainMode == 1) {
        density += 0.46 * grain(floor(pixel));
        density += 0.21 * grain(floor(pixel / 3.0));
    } else if (p.grainMode == 2) {
        density += 0.28 * grain(floor(pixel));
        density += 0.60 * grain(floor(pixel / vec2(5.0, 2.0)));
    }
    // Black with alpha multiplies the desktop; white with alpha screens it.
    // Neither needs a copy of the desktop pixels or a compositor shader.
    bool lift = p.liftShadows != 0;
    float alpha = density * p.strength * (lift ? 0.5 : 1.0);
    vec4 paper = vec4(vec3(lift ? alpha : 0.0), alpha);

    if (p.lamp != 0) {
        float edge;
        if (p.lightBar != 0) {
            float spread = 1.0 - smoothstep(0.29, 0.54, abs(uv.x - 0.5));
            float down = 1.0 - smoothstep(0.02, 0.80, uv.y);
            edge = 1.0 - spread * down;
        } else {
            vec2 offset = (uv - p.lampCenter) * vec2(1.10, 0.96);
            edge = smoothstep(0.10, 0.77, length(offset));
        }
        bool amber = p.lamp == 2;
        float glow = (1.0 - edge) * (amber ? 0.12 : 0.07);
        float dim = edge * (amber ? 0.23 : 0.16);
        vec3 tint = amber ? vec3(1.0, 0.68, 0.35) : vec3(1.0, 0.85, 0.67);
        paper = vec4(tint * glow, glow + dim) + (1.0 - glow - dim) * paper;
    }
    fragColor = paper * p.qt_Opacity;
}
