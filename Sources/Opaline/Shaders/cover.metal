// The vertex function of all passes. One large triangle covers the target.

#include <metal_stdlib>
using namespace metal;

vertex float4 cover_target(uint index [[vertex_id]]) {
  return float4(4.0 * float2(index & 1, index >> 1) - 1.0, 0.0, 1.0);
}
