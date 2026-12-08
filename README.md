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
