# OpenPBR Realtime for Unity URP

An experimental OpenPBR-inspired real-time material shader and converter by ByKush24.

## Install
Unity 6000.6 / URP 17.6: Package Manager > Add package from git URL:
https://github.com/ByKush24/OpenPBR-Realtime.git

Remove any existing embedded copy first. For existing materials use Tools > OpenPBR > Refresh All Material Map Modes. Convert selected URP Lit or Autodesk Interactive materials via Tools > OpenPBR:

- **Convert Selected Materials (Copies):** creates separate material assets without changing originals or renderer assignments.
- **Convert Selected Materials (In Place):** updates writable standalone `.mat` assets, preserving their asset GUID and existing renderer/prefab references. Renames use AssetDatabase; material edits are registered with Undo, but file renames may require manual reversal.

Both modes replace standalone URP/HDRP name tokens with OpenPBR, or append `_OpenPBR` if no pipeline token is present. Existing OpenPBR tokens are not given a redundant suffix. Name collisions use Unity’s unique asset naming. HDRP naming support does not imply HDRP shader conversion support.

## v0.1.1
Auto, Enabled and Disabled map modes; absolute separate metalness and roughness maps; collapsible inspector. Auto detection is editor-side. Runtime assignments require explicit activation.

## Limitations
Prototype using URP lighting, not full OpenPBR compliance. Opaque/cutout only. Autodesk mapping is heuristic. Independent surface-map UV transforms. Stock auxiliary passes may not respect map overrides. Unity compilation and SRP Batcher compatibility remain unverified. Advanced lobes and hybrid reflections are not implemented.

## Credit
OpenPBR Realtime for Unity URP by ByKush24.
Visible credit is appreciated, not mandatory. See NOTICE and LICENSE.

## v0.1.2: packed surface maps
Choose Separate textures, ORM (glTF: R occlusion, G roughness, B metalness), or Custom packed in the material inspector. Custom supports RGBA channel selection and independent inversion (including smoothness to roughness). Disable sRGB on packed textures. Existing per-property Auto/Enabled/Disabled modes remain available. The packed shader variant uses one surface-map sample in place of separate metalness, roughness and occlusion samples. Existing materials default to separate textures. Editor texture packing tool is not included yet. Runtime keyword and map activation must be set explicitly; auxiliary passes and Unity compilation remain unverified.


## 0.2.0 integration preview

Shared forward/deferred surface evaluation; native depth and depth-normal passes; legacy scalar roughness migration; deferred Lit classification. Clear coat is forward-only in effect; shadow and meta passes still use URP Lit.

Target: Unity 6000.6 / URP 17.6. Runtime compilation and visual validation pending. Install both packages separately via their Git URLs for integrated use.


## 0.3.0 material fidelity
- Separate maps expose RGBA channel selection (and roughness inversion for smoothness inputs). Defaults remain R metallic, R roughness, G AO.
- Independent texture UV transforms, scalar fallbacks, optional normal-variance specular antialiasing, linear data-map import warnings.
- Material Debug exposes resolved roughness, F0, occlusion and tangent-space normal before lighting; disable it for normal rendering.
- Native ShadowCaster and Meta passes use the same surface map activation and UV conventions as forward/deferred. Clear coat remains forward-only under stock URP deferred.
- Tools > OpenPBR > Create Material Validation Grid creates twelve scalar reference materials and a linear RGBA texture-ramp test in the active scene. It writes assets into a uniquely named Assets/OpenPBRValidation folder.
- Copy/in-place conversion and material naming from previous revisions are preserved.

The package remains OpenPBR-inspired, using native URP direct/deferred lighting rather than a full OpenPBR layered BSDF. Unity shader compilation and visual tests for 0.3.0 are pending.
