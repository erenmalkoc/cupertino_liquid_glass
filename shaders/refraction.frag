// Edge refraction for CupertinoLiquidGlass, used as a backdrop ImageFilter.
//
// Inside a band along the rounded-rect outline, the backdrop is sampled from
// further inside the shape, so content bends like it does under a thick lens.
// The middle of the surface is left untouched.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;        // 0,1    backdrop texture size, set by the engine
uniform vec2 uOrigin;      // 2,3    surface top-left, physical px
uniform vec2 uRegion;      // 4,5    surface size, physical px
uniform vec4 uRadii;       // 6..9   topLeft, topRight, bottomRight, bottomLeft
uniform float uBand;       // 10     width of the bending band, physical px
uniform float uShift;      // 11     largest displacement, physical px
uniform float uDispersion; // 12     colour fringe, 0..1
uniform float uLegacyFlip; // 13     1 on Flutter < 3.46 (bottom-up GLES capture)
uniform sampler2D uTexture;

out vec4 fragColor;

vec4 backdrop(vec2 px) {
  vec2 uv = clamp(px / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  if (uLegacyFlip > 0.5) uv.y = 1.0 - uv.y;
#endif
  return texture(uTexture, uv);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 halfSize = uRegion * 0.5;
  vec2 p = frag - uOrigin - halfSize;

  float radius = p.x < 0.0 ? (p.y < 0.0 ? uRadii.x : uRadii.w)
                           : (p.y < 0.0 ? uRadii.y : uRadii.z);
  radius = min(radius, min(halfSize.x, halfSize.y));

  // Signed distance to the rounded rectangle and its outward normal.
  vec2 q = abs(p) - halfSize + radius;
  float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
  vec2 normal = max(q.x, q.y) > 0.0
      ? normalize(max(q, 0.0))
      : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
  normal *= sign(p);

  float t = clamp(1.0 + dist / max(uBand, 1.0), 0.0, 1.0); // 1 at the outline

  // This pass can cover far more than the surface, so everything outside the
  // band costs a single read.
  if (t > 0.0 && dist <= 0.5) {
    // Quadratic falloff: flat inside, strongest at the outline. A steeper curve
    // (a true circular bevel) folds the backdrop over itself and turns text to
    // mud.
    vec2 offset = -normal * t * t * uShift;
    vec4 mid = backdrop(frag + offset);
    float r = backdrop(frag + offset * (1.0 + uDispersion * 0.04)).r;
    float b = backdrop(frag + offset * (1.0 - uDispersion * 0.04)).b;
    fragColor = vec4(r, mid.g, b, mid.a);
  } else {
    fragColor = backdrop(frag);
  }
}
