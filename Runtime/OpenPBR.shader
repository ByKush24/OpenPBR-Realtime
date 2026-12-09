Shader "ByKush/OpenPBR Realtime"
{
 Properties
 {
 [HideInInspector] _BaseMode("Base Mode", Float) = 0
 [HideInInspector] _BaseActive("Base Active", Float) = 0
 [HideInInspector] _MetalMode("Metal Mode", Float) = 0
 [HideInInspector] _MetalActive("Metal Active", Float) = 0
 [HideInInspector] _RoughMode("Rough Mode", Float) = 0
 [HideInInspector] _RoughActive("Rough Active", Float) = 0
 [HideInInspector] _NormalMode("Normal Mode", Float) = 0
 [HideInInspector] _NormalActive("Normal Active", Float) = 0
 [HideInInspector] _AOMode("AO Mode", Float) = 0
 [HideInInspector] _AOActive("AO Active", Float) = 0
 [HideInInspector] _EmissionMode("Emission Mode", Float) = 0
 [HideInInspector] _EmissionActive("Emission Active", Float) = 0
 [HideInInspector] _MapSchema("Map Schema", Float) = 0
 [HideInInspector] _PackingMode("Packing Mode", Float) = 0
 [HideInInspector] _PackedMap("Packed Surface Map", 2D) = "white" {}
 [HideInInspector] _PackedAO("AO Channel", Float) = 0
 [HideInInspector] _PackedRough("Roughness Channel", Float) = 1
 [HideInInspector] _PackedMetal("Metalness Channel", Float) = 2
 [HideInInspector] _PackedAOInvert("Invert AO", Float) = 0
 [HideInInspector] _PackedRoughInvert("Invert Roughness", Float) = 0
 [HideInInspector] _PackedMetalInvert("Invert Metalness", Float) = 0
 [MainTexture] _BaseMap("Base Color", 2D) = "white" {}
 [MainColor] _BaseColor("Base Color", Color) = (1,1,1,1)
 _Metallic("Metalness", Range(0,1)) = 0
 _MetallicGlossMap("Metalness (R), legacy smoothness (A)", 2D) = "white" {}
 _MetalMapWeight("Use Metalness Map", Range(0,1)) = 0
 _Roughness("Specular Roughness", Range(0,1)) = 0.5
 _RoughnessMap("Roughness (R)", 2D) = "white" {}
 [Enum(RoughnessR,1,MetallicAlphaSmoothness,2,BaseAlphaSmoothness,3)] _RoughnessSource("Roughness Source", Float) = 0
 _SpecularIOR("Specular IOR", Range(1,2.5)) = 1.5
 _SpecularWeight("Specular Weight", Range(0,1)) = 1
 _BumpMap("Normal", 2D) = "bump" {}
 _BumpScale("Normal Strength", Range(0,2)) = 1
 _OcclusionMap("Occlusion (G)", 2D) = "white" {}
 _OcclusionStrength("Occlusion Strength", Range(0,1)) = 1
 _EmissionMap("Emission", 2D) = "white" {}
 [HDR] _EmissionColor("Emission Color", Color) = (0,0,0,0)
 _ClearCoatMask("Coat Weight", Range(0,1)) = 0
 _CoatRoughness("Coat Roughness", Range(0,1)) = 0.1
 [Toggle(_ALPHATEST_ON)] _AlphaClip("Alpha Clip", Float) = 0
 _Cutoff("Alpha Cutoff", Range(0,1)) = 0.5
 [Enum(UnityEngine.Rendering.CullMode)] _Cull("Cull", Float) = 2
 [ToggleOff(_RECEIVE_SHADOWS_OFF)] _ReceiveShadows("Receive Shadows", Float) = 1
 [HideInInspector] _Surface("Surface", Float) = 0
 [HideInInspector] _Smoothness("Legacy Smoothness", Float) = 0.5
 [HideInInspector] _SmoothnessTextureChannel("Legacy Channel", Float) = 0
 [HideInInspector] _ZWrite("ZWrite", Float) = 1
 [HideInInspector] _SrcBlend("SrcBlend", Float) = 1
 [HideInInspector] _DstBlend("DstBlend", Float) = 0
 }
 SubShader
 {
 Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" "UniversalMaterialType"="Lit" }
 Pass
 {
 Name "ForwardLit" Tags { "LightMode"="UniversalForward" }
 Cull [_Cull] ZWrite On
 HLSLPROGRAM
 #pragma target 4.5
 #pragma vertex Vert
 #pragma fragment Frag
 #pragma shader_feature_local_fragment _ALPHATEST_ON
 #pragma shader_feature_local_fragment _OPENPBR_PACKED
 #pragma shader_feature_local _RECEIVE_SHADOWS_OFF
 #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
 #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
 #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
 #pragma multi_compile_fragment _ _SHADOWS_SOFT
 #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
 #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
 #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
 #pragma multi_compile _ LIGHTMAP_ON
 #pragma multi_compile _ DIRLIGHTMAP_COMBINED
 #pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
 #pragma multi_compile _ SHADOWS_SHADOWMASK
 #pragma multi_compile_fog
 #pragma multi_compile_instancing
 #define _SPECULAR_SETUP 1
 #define _CLEARCOAT 1
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 #include "OpenPBRSurface.hlsl"
 half4 Frag(Varyings i):SV_Target { SurfaceData s; InputData d; BuildSurface(i,s,d); half4 c=UniversalFragmentPBR(d,s); c.rgb=MixFog(c.rgb,d.fogCoord); return c; }
 ENDHLSL
 }
 Pass
 {
 Name "GBuffer" Tags { "LightMode"="UniversalGBuffer" "UniversalMaterialType"="Lit" }
 Cull [_Cull] ZWrite On
 HLSLPROGRAM
 #pragma target 4.5
 #pragma vertex Vert
 #pragma fragment FragGBuffer
 #pragma exclude_renderers gles3 glcore
 #pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
 #pragma multi_compile_fragment _ _RENDER_PASS_ENABLED
 #pragma instancing_options renderinglayer
 #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
 #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/GBufferOutputFormat.hlsl"
 #pragma shader_feature_local_fragment _ALPHATEST_ON
 #pragma shader_feature_local_fragment _OPENPBR_PACKED
 #pragma shader_feature_local _RECEIVE_SHADOWS_OFF
 #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
 #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
 #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
 #pragma multi_compile_fragment _ _SHADOWS_SOFT
 #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
 #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
 #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
 #pragma multi_compile _ LIGHTMAP_ON
 #pragma multi_compile _ DIRLIGHTMAP_COMBINED
 #pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
 #pragma multi_compile _ SHADOWS_SHADOWMASK
 #pragma multi_compile_fog
 #pragma multi_compile_instancing
 #define _SPECULAR_SETUP 1
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/GBufferOutput.hlsl"
 #include "OpenPBRSurface.hlsl"
 GBufferFragOutput FragGBuffer(Varyings i) { SurfaceData s; InputData d; BuildSurface(i,s,d);
 BRDFData brdf; InitializeBRDFData(s,brdf);
 Light mainLight=GetMainLight(d.shadowCoord,d.positionWS,d.shadowMask);
 MixRealtimeAndBakedGI(mainLight,d.normalWS,d.bakedGI,d.shadowMask);
 half3 gi=GlobalIllumination(brdf,(BRDFData)0,0,d.bakedGI,s.occlusion,d.positionWS,d.normalWS,d.viewDirectionWS,d.normalizedScreenSpaceUV);
 return PackGBuffersBRDFData(brdf,d,s.smoothness,s.emission+gi,s.occlusion);
 }
 ENDHLSL
 }
 UsePass "Universal Render Pipeline/Lit/ShadowCaster"
 Pass
 {
 Name "DepthOnly" Tags { "LightMode"="DepthOnly" }
 Cull [_Cull] ZWrite On ColorMask R
 HLSLPROGRAM
 #pragma target 4.5
 #pragma vertex Vert
 #pragma fragment DepthFrag
 #pragma shader_feature_local_fragment _ALPHATEST_ON
 #pragma multi_compile_instancing
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 #include "OpenPBRSurface.hlsl"
 half4 DepthFrag(Varyings i):SV_Target { UNITY_SETUP_INSTANCE_ID(i);
 #if defined(_ALPHATEST_ON)
 half alpha=(_BaseActive>0.5?SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,TRANSFORM_TEX(i.uv,_BaseMap)).a:1)*_BaseColor.a;
 clip(alpha-_Cutoff);
 #endif
 return i.positionCS.z;
 }
 ENDHLSL
 }
 Pass
 {
 Name "DepthNormals" Tags { "LightMode"="DepthNormals" }
 Cull [_Cull] ZWrite On
 HLSLPROGRAM
 #pragma target 4.5
 #pragma vertex Vert
 #pragma fragment NormalFrag
 #pragma shader_feature_local_fragment _ALPHATEST_ON
 #pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
 #pragma multi_compile_instancing
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
 #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
 #include "OpenPBRSurface.hlsl"
 half4 NormalFrag(Varyings i):SV_Target { UNITY_SETUP_INSTANCE_ID(i);
 #if defined(_ALPHATEST_ON)
 clip((_BaseActive>0.5?SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,TRANSFORM_TEX(i.uv,_BaseMap)).a:1)*_BaseColor.a-_Cutoff);
 #endif
 half3 n=normalize(i.normalWS); half3 t=normalize(i.tangentWS.xyz);
 half3 ts=_NormalActive>0.5?UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap,sampler_BumpMap,TRANSFORM_TEX(i.uv,_BumpMap)),_BumpScale):half3(0,0,1);
 n=NormalizeNormalPerPixel(TransformTangentToWorld(ts,half3x3(t,cross(n,t)*i.tangentWS.w,n)));
 #if defined(_GBUFFER_NORMALS_OCT)
 return half4(PackFloat2To888(saturate(PackNormalOctQuadEncode(n)*0.5+0.5)),0);
 #else
 return half4(n,0);
 #endif
 }
 ENDHLSL
 }
 UsePass "Universal Render Pipeline/Lit/Meta"
 }
 FallBack Off
 CustomEditor "ByKush.OpenPBRInspector"
}
