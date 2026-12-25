// Light pass. It lights the carved stone. It runs when the light or the body tone changes.

#include "optics.h"

// StoneRenderer.swift has the same structure, in the same order.
struct LightOptions {
  float2 light;  // Tilt of the light.
  float tone;    // Body tone. 1 is the light opal of the photo. 0 is black opal.
};

fragment float4 light_stone(float4 position [[position]],
                            constant LightOptions &options [[buffer(0)]],
                            texture2d<float> lattices [[texture(0)]],
                            texture2d<float> bodies [[texture(1)]],
                            texture2d<float> spectrum [[texture(2)]]) {
  float4 lattice = lattices.read(uint2(position.xy));
  float4 body = bodies.read(uint2(position.xy));
  float3 black = body.rgb * body.rgb * float3(0.10, 0.07, 0.16) + float3(0.002, 0.003, 0.012);
  float3 rock = mix(black, body.rgb, options.tone);
  float3 fire = find_fire(spectrum, lattice.xyz, options.light);
  float power = max(fire.r, max(fire.g, fire.b));
  // The milk of a light opal makes the fire pale.
  float3 plate = fire * mix(1.5, 0.96, power) + 0.05 * options.tone;
  return float4(mix(rock, plate, lattice.w * smoothstep(0.02, 0.45, power)), body.a);
}
