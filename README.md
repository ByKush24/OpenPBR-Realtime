# OpenPBR Realtime for Unity URP

An experimental OpenPBR-inspired real-time material shader and converter by ByKush24.

## Install
Unity 6000.6 / URP 17.6: Package Manager > Add package from git URL:
https://github.com/ByKush24/OpenPBR-Realtime.git

Remove any existing embedded copy first. For existing materials use Tools > OpenPBR > Refresh All Material Map Modes. Convert selected URP Lit or Autodesk Interactive materials via Tools > OpenPBR > Convert Selected Materials (Copies).

## v0.1.1
Auto, Enabled and Disabled map modes; absolute separate metalness and roughness maps; collapsible inspector. Auto detection is editor-side. Runtime assignments require explicit activation.

## Limitations
Prototype using URP lighting, not full OpenPBR compliance. Opaque/cutout only. Autodesk mapping is heuristic. Shared UV transform. Stock auxiliary passes may not respect map overrides. Unity compilation and SRP Batcher compatibility remain unverified. Advanced lobes and hybrid reflections are not implemented.

## Credit
OpenPBR Realtime for Unity URP by ByKush24.
Visible credit is appreciated, not mandatory. See NOTICE and LICENSE.

## v0.1.2: packed surface maps
Choose Separate textures, ORM (glTF: R occlusion, G roughness, B metalness), or Custom packed in the material inspector. Custom supports RGBA channel selection and independent inversion (including smoothness to roughness). Disable sRGB on packed textures. Existing per-property Auto/Enabled/Disabled modes remain available. The packed shader variant uses one surface-map sample in place of separate metalness, roughness and occlusion samples. Existing materials default to separate textures. Editor texture packing tool is not included yet. Runtime keyword and map activation must be set explicitly; auxiliary passes and Unity compilation remain unverified.


## 0.2.0 integration preview

Shared forward/deferred surface evaluation; native depth and depth-normal passes; legacy scalar roughness migration; deferred Lit classification. Clear coat is forward-only in effect; shadow and meta passes still use URP Lit.

Target: Unity 6000.6 / URP 17.6. Runtime compilation and visual validation pending. Install both packages separately via their Git URLs for integrated use.
