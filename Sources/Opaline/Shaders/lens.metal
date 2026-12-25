// Lens pass. It shows the lit stone through a macro lens with a small depth of field.
// Then it covers the stone with the glass of each Lens. All lengths are in px, and the y axis points down.

#include "optics.h"

// StoneRenderer.swift has the same structures, in the same order.
struct ViewOptions {
  float2 size;    // Output size.
  float2 light;   // Tilt of the light.
  float3 veil;    // Light that the milky stone scatters in front of the vein.
  float blur;     // Blur at full defocus, in texels of the scene.
  float focus;    // 1 has the vein in focus. 0 has all of the stone out of focus.
  float scale;    // px for each point.
  uint glass_count;
};

struct GlassShape {
  float2 center;
  float2 extent;     // Half of the size.
  float radius;      // Corner radius.
  float zoom;        // How much larger the stone is behind the middle of the glass.
  float bend;        // How far the rim bends the light.
  float depth;       // Width of the curved rim, as a part of half of the smaller side.
  float dispersion;  // How much the rim separates the colors.
  float frost;       // Blur of the stone behind the glass.
};

constant float GLASS_INDEX = 1.5;
constant int COLOR_STEPS = 9;       // Reads for the colors of the rim.
constant float COLOR_SPREAD = 0.09;  // Difference of the bend for red and for blue, at a dispersion of 1.

// x: distance to the border, positive inside. yz: direction to the nearest border.
static float3 _find_border(float2 point, float2 extent, float radius, float softness) {
  float2 corner = abs(point) - extent + radius;
  float inset = radius - length(max(corner, 0.0)) - min(max(corner.x, corner.y), 0.0);
  // The curves of two borders meet in a corner. A soft corner hides the crease between them.
  float2 direction = corner + sqrt(corner * corner + softness * softness);
  return float3(inset, normalize(direction) * sign(point));
}

static float3 _read_stone(texture2d<float> scene, float2 point, float blur, constant ViewOptions &view) {
  float2 uv = point / view.size;
  return mix(read_soft(scene, uv, log2(1.0 + blur)).rgb, view.veil, 0.14);
}

// Blue light bends more than red light. Each read has one color of the spectrum.
static float3 _read_spectrum(texture2d<float> scene, float2 point, float2 shift, float blur, float dispersion,
                             constant ViewOptions &view) {
  float3 total = float3(0.0);
  float3 weights = float3(0.0);
  for (int index = 0; index < COLOR_STEPS; index++) {
    float place = 2.0 * float(index) / float(COLOR_STEPS - 1) - 1.0;  // -1 is red, 1 is blue.
    float3 weight = max(1.0 - 1.4 * abs(place - float3(-0.65, 0.0, 0.65)), 0.0);
    total += weight * _read_stone(scene, point + shift * (1.0 + COLOR_SPREAD * dispersion * place), blur, view);
    weights += weight;
  }
  return total / weights;
}

// The shadow of the glass on the stone. The glass collects light, and this light makes a bright line in the shadow.
static float3 _shade_stone(float3 color, float2 point, float3 border, float2 lamp, constant GlassShape &glass) {
  float side = min(glass.extent.x, glass.extent.y);
  float drop = _find_border(point + 0.12 * side * lamp, glass.extent, glass.radius, 1.0).x;
  float shadow = smoothstep(-0.30 * side, 0.10 * side, drop);
  float glow = pow(max(-dot(border.yz, lamp), 0.0), 4.0) * exp(14.0 * border.x / side);
  return color * (1.0 - 0.50 * shadow * shadow + 0.90 * glow);
}

static float3 _fill_glass(texture2d<float> scene, float2 point, float3 border, float2 lamp, constant GlassShape &glass,
                          constant ViewOptions &view) {
  float bevel = max(glass.depth * min(glass.extent.x, glass.extent.y), 1.0);

  // The rim is a convex curve. "rise" is 1 at the border and 0 on the flat middle.
  float rise = 1.0 - saturate(border.x / bevel);
  float arch = max(1.0 - rise * rise * rise, 0.02);
  float height = pow(arch, 1.0 / 3.0);
  float slope = rise * rise * pow(arch, -2.0 / 3.0);
  float3 normal = normalize(float3(border.yz * slope, 1.0));
  float3 ray = refract(float3(0.0, 0.0, -1.0), normal, 1.0 / GLASS_INDEX);
  float2 shift = glass.bend * bevel * (0.25 + 0.75 * height) * ray.xy / -ray.z;

  float2 target = glass.center + point / glass.zoom;
  // The blur hides the distance between two reads: from pixel to pixel, and from color to color.
  float2 stretch = fwidth(target + shift);
  float gap = COLOR_SPREAD * glass.dispersion * length(shift) / float(COLOR_STEPS);
  float density = float(scene.get_width()) / view.size.x;
  float blur = density * length(float3(0.5 * max(stretch.x, stretch.y), 1.4 * gap, glass.frost));
  float3 color = _read_spectrum(scene, target, shift, blur, glass.dispersion, view);

  // Glass takes some light away where the path through it is long.
  color *= mix(float3(1.0), float3(0.80, 0.90, 1.0), 0.6 * rise);

  // The lamp shines on the rim that faces it, and again inside the opposite rim.
  float facing = dot(normal.xy, lamp);
  color += color * 1.6 * pow(max(-facing, 0.0), 2.0);
  float3 toward = normalize(float3(lamp * 0.95, 1.0));
  float shine = max(dot(normal, toward), 0.0);
  float gloss = (0.30 * pow(shine, 40.0) + 0.70 * pow(shine, 400.0)) * smoothstep(0.02, 0.35, rise);
  float edge = 1.0 - smoothstep(0.0, 1.1 * view.scale, abs(border.x - 0.6 * view.scale));
  float rim = edge * (0.08 + 0.92 * facing * facing);
  color *= 1.0 - 0.45 * exp(-0.5 * border.x / view.scale) * (1.0 - facing * facing);
  return color + float3(0.92, 0.96, 1.0) * (gloss + 0.80 * rim);
}

static float3 _cover_stone(float3 color, texture2d<float> scene, float2 position, constant GlassShape &glass,
                           constant ViewOptions &view) {
  float2 point = position - glass.center;
  float bevel = glass.depth * min(glass.extent.x, glass.extent.y);
  float3 border = _find_border(point, glass.extent, glass.radius, max(bevel - glass.radius, 1.0));
  float2 lamp = normalize(float2(-0.58, -0.81) + float2(1.6, -1.6) * view.light);
  color = _shade_stone(color, point, border, lamp, glass);
  // "fwidth" compares two pixels, so the glass must also run just outside the border.
  if (border.x < -2.0) return color;
  float3 filled = _fill_glass(scene, point, border, lamp, glass, view);
  return mix(color, filled, saturate(border.x + 0.5));
}

fragment float4 show_stone(float4 position [[position]],
                           constant ViewOptions &view [[buffer(0)]],
                           constant GlassShape *glasses [[buffer(1)]],
                           texture2d<float> scene [[texture(0)]]) {
  float defocus = mix(1.0, scene.sample(LINEAR, position.xy / view.size, level(0.0)).a, view.focus);
  float3 color = _read_stone(scene, position.xy, view.blur * defocus, view);
  for (uint index = 0; index < view.glass_count; index++) {
    color = _cover_stone(color, scene, position.xy, glasses[index], view);
  }
  return float4(encode_display(color, position.xy), 1.0);
}
