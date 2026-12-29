/// The glass itself. It is compiled when the app starts, so building the app needs no Metal Toolchain.
let glassShader = """
#include <metal_stdlib>
using namespace metal;

/// How far a point is outside a rounded rectangle. Negative inside.
static float plate(float2 p, float2 half_, float r) {
    float2 q = abs(p) - half_ + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

/// Joins two shapes with a neck between them. `k` is how far apart they start to pull on each other.
static float join(float a, float b, float k) {
    if (k < 0.5) return min(a, b);
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * h * k / 6.0;
}

/// Every drop is five numbers: middle x and y, half its width and height, and its corner radius.
static float drops(float2 p, constant float *d, int n, float melt) {
    float s = 1e5;
    for (int i = 0; i + 4 < n; i += 5) s = join(s, plate(p - float2(d[i], d[i + 1]), float2(d[i + 2], d[i + 3]), d[i + 4]), melt);
    return s;
}

/// Where a ray that comes straight down through the glass lands, measured from where it went in.
static float2 bend(float2 slope, float height, float index) {
    float3 normal = normalize(float3(-slope, 1.0));
    float3 ray = refract(float3(0, 0, -1), normal, 1.0 / index);
    return ray.xy / max(-ray.z, 0.05) * height;
}

struct Glass { float2 size; float melt, index, depth, split, frost; int n; };
struct Corner { float4 at [[position]]; float2 uv; };

/// One triangle that covers the window.
vertex Corner cover(uint i [[vertex_id]]) {
    float2 q = float2((i << 1) & 2, i & 2);
    return { float4(q * float2(2, -2) + float2(-1, 1), 0, 1), q };
}

fragment half4 liquidGlass(Corner in [[stage_in]], texture2d<half> picture [[texture(0)]], constant Glass &g_ [[buffer(0)]], constant float *d [[buffer(1)]]) {
    constexpr sampler smooth(filter::linear, mip_filter::linear, address::mirrored_repeat);
    float2 p = in.uv * g_.size;
    int n = g_.n; float melt = g_.melt, index = g_.index, depth = g_.depth, split = g_.split, frost = g_.frost;
    float s = drops(p, d, n, melt);
    half4 behind = picture.sample(smooth, (p) / g_.size);

    // Outside the glass there is only its soft shadow.
    float under = drops(p - float2(0, 14), d, n, melt);
    behind.rgb *= 1.0 - 0.30 * exp(-max(under, 0.0) / 16.0) * smoothstep(-1.0, 3.0, s);
    if (s > 1.0) return behind;

    // The edge is a quarter of a squircle, `depth` wide: height = (1 - (1 - t)^4)^(1/4). A circle would leave a visible crease where the flat top begins.
    float2 e = float2(1, 0);
    float2 out = float2(drops(p + e.xy, d, n, melt) - drops(p - e.xy, d, n, melt), drops(p + e.yx, d, n, melt) - drops(p - e.yx, d, n, melt)) * 0.5;
    float t = clamp(-s / depth, 0.0, 1.0), u = 1.0 - t, rise = pow(max(1.0 - u * u * u * u, 1e-5), 0.25);
    float2 slope = -out * min(u * u * u / (rise * rise * rise), 7.0);
    float height = depth * rise + 10.0;

    // Blue light bends more than red.
    float2 r = bend(slope, height, max(1.0, index - split)), g = bend(slope, height, index), b = bend(slope, height, index + split);
    half4 seen = half4(0);
    if (frost < 0.5) seen = half4(picture.sample(smooth, (p + r) / g_.size).r, picture.sample(smooth, (p + g) / g_.size).g, picture.sample(smooth, (p + b) / g_.size).b, 1);
    else {
        // Frosted glass scatters each ray a little: 16 of them, on a sunflower spiral.
        for (int i = 0; i < 16; i++) { float a = 2.39996 * i, f = frost * sqrt((i + 0.5) / 16.0); float2 o = float2(cos(a), sin(a)) * f; seen += half4(picture.sample(smooth, (p + r + o) / g_.size).r, picture.sample(smooth, (p + g + o) / g_.size).g, picture.sample(smooth, (p + b + o) / g_.size).b, 1) / 16.0h; }
    }

    // More light is mirrored where the surface is steep (Schlick), and a lamp stands at the top left.
    float3 normal = normalize(float3(-slope, 1.0));
    float zero = pow((index - 1.0) / (index + 1.0), 2.0), mirror = zero + (1.0 - zero) * pow(1.0 - normal.z, 5.0);
    float lamp = max(dot(normal, normalize(float3(-0.55, -0.75, 0.42))), 0.0), back = max(dot(normal, normalize(float3(0.55, 0.75, 0.42))), 0.0);
    seen.rgb = mix(seen.rgb, half3(0.96, 0.98, 1.0), half(clamp(mirror * 0.7, 0.0, 0.55)));
    seen.rgb += half3(half(pow(lamp, 14.0) * 0.9 + pow(back, 18.0) * 0.5));

    return mix(behind, seen, half(1.0 - smoothstep(-0.75, 0.75, s)));
}
"""
