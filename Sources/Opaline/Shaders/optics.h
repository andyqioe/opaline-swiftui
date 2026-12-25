// Optics that all passes use.

#pragma once

#include "noise.h"

constant float PLANE_SPACING = 0.816;  // Distance of (111) planes / sphere diameter.
constant float OPAL_INDEX = 1.45;      // Refractive index of opal.
constant float2 VISIBLE_NM = float2(380.0, 720.0);

constexpr sampler LINEAR(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::nearest);

static float3 decode_srgb(float3 color) {
  return mix(color / 12.92, pow((color + 0.055) / 1.055, float3(2.4)), step(0.04045, color));
}

// Encodes a color for the display. A small noise hides the steps between the 8-bit levels.
static float3 encode_display(float3 color, float2 texel) {
  color = max(color, 0.0);
  float3 luck = random_cell(floor(texel), 90.0);
  float3 encoded = mix(color * 12.92, 1.055 * pow(color, float3(1.0 / 2.4)) - 0.055, step(0.0031308, color));
  return encoded + (luck.x + luck.y - 1.0) / 255.0;
}

// One mip level through a cubic B-spline filter. Four linear reads do the work of 16.
static float4 _read_level(texture2d<float> map, float2 uv, float mip) {
  float2 size = float2(map.get_width(uint(mip)), map.get_height(uint(mip)));
  float2 texel = uv * size - 0.5;
  float2 blend = fract(texel);
  float2 rest = 1.0 - blend;
  float2 first = rest * rest * rest / 6.0;
  float2 last = blend * blend * blend / 6.0;
  float2 second = 2.0 / 3.0 - 0.5 * blend * blend * (2.0 - blend);
  float2 low = first + second;
  float2 high = 1.0 - low;
  float2 base = floor(texel) + 0.5;
  float2 near = (base - 1.0 + second / low) / size;
  float2 far = (base + 1.0 + last / high) / size;
  float4 top_left = map.sample(LINEAR, near, level(mip));
  float4 top_right = map.sample(LINEAR, float2(far.x, near.y), level(mip));
  float4 bottom_left = map.sample(LINEAR, float2(near.x, far.y), level(mip));
  float4 bottom_right = map.sample(LINEAR, far, level(mip));
  return mix(mix(bottom_right, bottom_left, low.x), mix(top_right, top_left, low.x), low.y);
}

// A soft read between two mip levels. The result shows no texel grid.
static float4 read_soft(texture2d<float> map, float2 uv, float lod) {
  float mip = floor(lod);
  return mix(_read_level(map, uv, mip), _read_level(map, uv, mip + 1.0), lod - mip);
}

// Bragg's law for opal: wavelength = 2 d sqrt(n^2 - sin^2(angle)).
// "tilt" is the angle of the lattice to the viewer. "light" moves the angle that shines.
static float3 find_fire(texture2d<float> spectrum, float3 lattice, float2 light) {
  float2 tilt = lattice.xy + light;
  float slope = min(dot(tilt, tilt), 0.96);
  float wavelength = 2000.0 * PLANE_SPACING * lattice.z * sqrt(OPAL_INDEX * OPAL_INDEX - slope);
  float place = (wavelength - VISIBLE_NM.x) / (VISIBLE_NM.y - VISIBLE_NM.x);
  float strength = exp(-slope * 2.2);
  return spectrum.sample(LINEAR, float2(place, 0.5), level(0.0)).rgb * strength;
}
