// Noise with an integer hash. The stone is the same on every GPU.

#pragma once

#include <metal_stdlib>
using namespace metal;

/*
The hash function PCG3D. Source: https://github.com/markjarzynski/PCG3D
The paper: "Hash Functions for GPU Rendering", JCGT 9(3), 2020.

Copyright 2020 Mark Jarzynski & Marc Olano

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
associated documentation files (the "Software"), to deal in the Software without restriction,
including without limitation the rights to use, copy, modify, merge, publish, distribute,
sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial
portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT
NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES
OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
*/
inline uint3 _scramble(uint3 seed) {
  seed = seed * 1664525u + 1013904223u;
  seed.x += seed.y * seed.z;
  seed.y += seed.z * seed.x;
  seed.z += seed.x * seed.y;
  seed ^= seed >> 16u;
  seed.x += seed.y * seed.z;
  seed.y += seed.z * seed.x;
  seed.z += seed.x * seed.y;
  return seed;
}

// Three random numbers from 0 to 1 for one cell of one layer.
inline float3 random_cell(float2 cell, float layer) {
  uint3 seed = uint3(int3(float3(cell, layer)) + 32768);
  return float3(_scramble(seed)) / 4294967295.0;
}

// Gradient noise from -1 to 1.
inline float smooth_noise(float2 point, float layer) {
  float2 cell = floor(point);
  float2 local = point - cell;
  float2 blend = local * local * local * (local * (local * 6.0 - 15.0) + 10.0);
  float4 slopes = float4(0.0);
  for (int index = 0; index < 4; index++) {
    float2 corner = float2(index & 1, index >> 1);
    float turn = random_cell(cell + corner, layer).x * 6.2831853;
    slopes[index] = dot(float2(cos(turn), sin(turn)), local - corner);
  }
  float2 rows = mix(slopes.xz, slopes.yw, blend.x);
  return 1.5 * mix(rows.x, rows.y, blend.y);
}

// A sum of noise octaves from -1 to 1.
inline float layered_noise(float2 point, float layer, int octaves) {
  const float2x2 turn = float2x2(float2(0.8, 0.6), float2(-0.6, 0.8));
  float total = 0.0;
  float weight = 0.5;
  for (int octave = 0; octave < octaves; octave++) {
    total += weight * smooth_noise(point, layer + float(octave));
    point = turn * point * 2.03;
    weight *= 0.5;
  }
  return total;
}
