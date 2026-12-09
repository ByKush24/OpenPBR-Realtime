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
 TEXTURE2D(_BaseMap); SAMPLER(sampler_BaseMap);
 TEXTURE2D(_MetallicGlossMap); SAMPLER(sampler_MetallicGlossMap);
 TEXTURE2D(_RoughnessMap); SAMPLER(sampler_RoughnessMap);
 TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
 TEXTURE2D(_OcclusionMap); SAMPLER(sampler_OcclusionMap);
 TEXTURE2D(_EmissionMap); SAMPLER(sampler_EmissionMap);
 TEXTURE2D(_PackedMap); SAMPLER(sampler_PackedMap);
 CBUFFER_START(UnityPerMaterial)
 float4 _BaseMap_ST; half4 _BaseColor, _EmissionColor;
 half _Metallic, _MetalMapWeight, _Roughness, _RoughnessSource, _SpecularIOR, _SpecularWeight, _BumpScale, _OcclusionStrength, _ClearCoatMask, _CoatRoughness, _Cutoff;
 half _BaseActive,_MetalActive,_RoughActive,_NormalActive,_AOActive,_EmissionActive;
 half _PackedAO,_PackedRough,_PackedMetal,_PackedAOInvert,_PackedRoughInvert,_PackedMetalInvert;
 CBUFFER_END
 half PackedChannel(half4 v,half c,half inv){half x=c<0.5?v.r:c<1.5?v.g:c<2.5?v.b:v.a;return lerp(x,1-x,inv);}
 struct Attributes { float4 positionOS:POSITION; float3 normalOS:NORMAL; float4 tangentOS:TANGENT; float2 uv:TEXCOORD0; float2 lightmapUV:TEXCOORD1; UNITY_VERTEX_INPUT_INSTANCE_ID };
 struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; float3 positionWS:TEXCOORD1; half3 normalWS:TEXCOORD2; half4 tangentWS:TEXCOORD3; DECLARE_LIGHTMAP_OR_SH(lightmapUV, vertexSH, 4); half4 fogVertex:TEXCOORD5; UNITY_VERTEX_INPUT_INSTANCE_ID UNITY_VERTEX_OUTPUT_STEREO };
 Varyings Vert(Attributes v) { Varyings o=(Varyings)0; UNITY_SETUP_INSTANCE_ID(v); UNITY_TRANSFER_INSTANCE_ID(v,o); UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o); VertexPositionInputs p=GetVertexPositionInputs(v.positionOS.xyz); VertexNormalInputs n=GetVertexNormalInputs(v.normalOS,v.tangentOS); o.positionCS=p.positionCS; o.positionWS=p.positionWS; o.normalWS=n.normalWS; o.tangentWS=half4(n.tangentWS,v.tangentOS.w*GetOddNegativeScale()); o.uv=TRANSFORM_TEX(v.uv,_BaseMap); OUTPUT_LIGHTMAP_UV(v.lightmapUV,unity_LightmapST,o.lightmapUV); OUTPUT_SH(o.normalWS,o.vertexSH); o.fogVertex=half4(ComputeFogFactor(p.positionCS.z),VertexLighting(p.positionWS,n.normalWS)); return o; }
 void BuildSurface(Varyings i, out SurfaceData s, out InputData d) { UNITY_SETUP_INSTANCE_ID(i); UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i); half4 base=(_BaseActive>0.5 ? SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,i.uv) : half4(1,1,1,1))*_BaseColor;
 #if defined(_ALPHATEST_ON)
 clip(base.a-_Cutoff);
 #endif
 half m,r,ao;
 #if defined(_OPENPBR_PACKED)
 half4 packed=SAMPLE_TEXTURE2D(_PackedMap,sampler_PackedMap,i.uv);
 m=_MetalActive>0.5?PackedChannel(packed,_PackedMetal,_PackedMetalInvert):_Metallic;
 r=_RoughActive>0.5?PackedChannel(packed,_PackedRough,_PackedRoughInvert):_Roughness;
 ao=_AOActive>0.5?lerp(1,PackedChannel(packed,_PackedAO,_PackedAOInvert),_OcclusionStrength):1;
 #else
 half4 metalTex=half4(1,1,1,1); if(_MetalActive>0.5 || (_RoughActive>0.5 && _RoughnessSource>1.5 && _RoughnessSource<2.5)) metalTex=SAMPLE_TEXTURE2D(_MetallicGlossMap,sampler_MetallicGlossMap,i.uv); m=saturate(_MetalActive>0.5 ? metalTex.r : _Metallic); r=_Roughness; if(_RoughActive>0.5) { if(_RoughnessSource>2.5) r=1-SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,i.uv).a*(1-_Roughness); else if(_RoughnessSource>1.5) r=1-metalTex.a*(1-_Roughness); else r=SAMPLE_TEXTURE2D(_RoughnessMap,sampler_RoughnessMap,i.uv).r; }
 ao=_AOActive>0.5 ? lerp(1,SAMPLE_TEXTURE2D(_OcclusionMap,sampler_OcclusionMap,i.uv).g,_OcclusionStrength) : 1;
 #endif
 half f=(_SpecularIOR-1)/(_SpecularIOR+1); half f0=f*f*_SpecularWeight;
 s=(SurfaceData)0; s.albedo=base.rgb*(1-m)*(1-f0)/max(0.001h,1-max(max(lerp(f0.xxx,base.rgb,m).r,lerp(f0.xxx,base.rgb,m).g),lerp(f0.xxx,base.rgb,m).b)); s.specular=lerp(f0.xxx,base.rgb,m); s.smoothness=1-clamp(r,0.045,1); s.normalTS=_NormalActive>0.5 ? UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap,sampler_BumpMap,i.uv),_BumpScale) : half3(0,0,1); s.occlusion=ao; s.emission=(_EmissionActive>0.5 ? SAMPLE_TEXTURE2D(_EmissionMap,sampler_EmissionMap,i.uv).rgb : half3(1,1,1))*_EmissionColor.rgb; s.alpha=1; s.clearCoatMask=_ClearCoatMask; s.clearCoatSmoothness=1-_CoatRoughness;
 d=(InputData)0; d.positionWS=i.positionWS; d.positionCS=i.positionCS; half3 n=normalize(i.normalWS); half3 t=normalize(i.tangentWS.xyz); d.normalWS=NormalizeNormalPerPixel(TransformTangentToWorld(s.normalTS,half3x3(t,cross(n,t)*i.tangentWS.w,n))); d.viewDirectionWS=GetWorldSpaceNormalizeViewDir(i.positionWS);
 #if defined(_MAIN_LIGHT_SHADOWS_SCREEN)
 d.shadowCoord=ComputeScreenPos(TransformWorldToHClip(i.positionWS));
 #else
 d.shadowCoord=TransformWorldToShadowCoord(i.positionWS);
 #endif
 d.fogCoord=i.fogVertex.x; d.vertexLighting=i.fogVertex.yzw; d.bakedGI=SAMPLE_GI(i.lightmapUV,i.vertexSH,d.normalWS); d.normalizedScreenSpaceUV=GetNormalizedScreenSpaceUV(i.positionCS); d.shadowMask=SAMPLE_SHADOWMASK(i.lightmapUV); }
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
 TEXTURE2D(_BaseMap); SAMPLER(sampler_BaseMap);
 TEXTURE2D(_MetallicGlossMap); SAMPLER(sampler_MetallicGlossMap);
 TEXTURE2D(_RoughnessMap); SAMPLER(sampler_RoughnessMap);
 TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
 TEXTURE2D(_OcclusionMap); SAMPLER(sampler_OcclusionMap);
 TEXTURE2D(_EmissionMap); SAMPLER(sampler_EmissionMap);
 TEXTURE2D(_PackedMap); SAMPLER(sampler_PackedMap);
 CBUFFER_START(UnityPerMaterial)
 float4 _BaseMap_ST; half4 _BaseColor, _EmissionColor;
 half _Metallic, _MetalMapWeight, _Roughness, _RoughnessSource, _SpecularIOR, _SpecularWeight, _BumpScale, _OcclusionStrength, _ClearCoatMask, _CoatRoughness, _Cutoff;
 half _BaseActive,_MetalActive,_RoughActive,_NormalActive,_AOActive,_EmissionActive;
 half _PackedAO,_PackedRough,_PackedMetal,_PackedAOInvert,_PackedRoughInvert,_PackedMetalInvert;
 CBUFFER_END
 half PackedChannel(half4 v,half c,half inv){half x=c<0.5?v.r:c<1.5?v.g:c<2.5?v.b:v.a;return lerp(x,1-x,inv);}
 struct Attributes { float4 positionOS:POSITION; float3 normalOS:NORMAL; float4 tangentOS:TANGENT; float2 uv:TEXCOORD0; float2 lightmapUV:TEXCOORD1; UNITY_VERTEX_INPUT_INSTANCE_ID };
 struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; float3 positionWS:TEXCOORD1; half3 normalWS:TEXCOORD2; half4 tangentWS:TEXCOORD3; DECLARE_LIGHTMAP_OR_SH(lightmapUV, vertexSH, 4); half4 fogVertex:TEXCOORD5; UNITY_VERTEX_INPUT_INSTANCE_ID UNITY_VERTEX_OUTPUT_STEREO };
 Varyings Vert(Attributes v) { Varyings o=(Varyings)0; UNITY_SETUP_INSTANCE_ID(v); UNITY_TRANSFER_INSTANCE_ID(v,o); UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o); VertexPositionInputs p=GetVertexPositionInputs(v.positionOS.xyz); VertexNormalInputs n=GetVertexNormalInputs(v.normalOS,v.tangentOS); o.positionCS=p.positionCS; o.positionWS=p.positionWS; o.normalWS=n.normalWS; o.tangentWS=half4(n.tangentWS,v.tangentOS.w*GetOddNegativeScale()); o.uv=TRANSFORM_TEX(v.uv,_BaseMap); OUTPUT_LIGHTMAP_UV(v.lightmapUV,unity_LightmapST,o.lightmapUV); OUTPUT_SH(o.normalWS,o.vertexSH); o.fogVertex=half4(ComputeFogFactor(p.positionCS.z),VertexLighting(p.positionWS,n.normalWS)); return o; }
 void BuildSurface(Varyings i, out SurfaceData s, out InputData d) { UNITY_SETUP_INSTANCE_ID(i); UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i); half4 base=(_BaseActive>0.5 ? SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,i.uv) : half4(1,1,1,1))*_BaseColor;
 #if defined(_ALPHATEST_ON)
 clip(base.a-_Cutoff);
 #endif
 half m,r,ao;
 #if defined(_OPENPBR_PACKED)
 half4 packed=SAMPLE_TEXTURE2D(_PackedMap,sampler_PackedMap,i.uv);
 m=_MetalActive>0.5?PackedChannel(packed,_PackedMetal,_PackedMetalInvert):_Metallic;
 r=_RoughActive>0.5?PackedChannel(packed,_PackedRough,_PackedRoughInvert):_Roughness;
 ao=_AOActive>0.5?lerp(1,PackedChannel(packed,_PackedAO,_PackedAOInvert),_OcclusionStrength):1;
 #else
 half4 metalTex=half4(1,1,1,1); if(_MetalActive>0.5 || (_RoughActive>0.5 && _RoughnessSource>1.5 && _RoughnessSource<2.5)) metalTex=SAMPLE_TEXTURE2D(_MetallicGlossMap,sampler_MetallicGlossMap,i.uv); m=saturate(_MetalActive>0.5 ? metalTex.r : _Metallic); r=_Roughness; if(_RoughActive>0.5) { if(_RoughnessSource>2.5) r=1-SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,i.uv).a*(1-_Roughness); else if(_RoughnessSource>1.5) r=1-metalTex.a*(1-_Roughness); else r=SAMPLE_TEXTURE2D(_RoughnessMap,sampler_RoughnessMap,i.uv).r; }
 ao=_AOActive>0.5 ? lerp(1,SAMPLE_TEXTURE2D(_OcclusionMap,sampler_OcclusionMap,i.uv).g,_OcclusionStrength) : 1;
 #endif
 half f=(_SpecularIOR-1)/(_SpecularIOR+1); half f0=f*f*_SpecularWeight;
 s=(SurfaceData)0; s.albedo=base.rgb*(1-m)*(1-f0)/max(0.001h,1-max(max(lerp(f0.xxx,base.rgb,m).r,lerp(f0.xxx,base.rgb,m).g),lerp(f0.xxx,base.rgb,m).b)); s.specular=lerp(f0.xxx,base.rgb,m); s.smoothness=1-clamp(r,0.045,1); s.normalTS=_NormalActive>0.5 ? UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap,sampler_BumpMap,i.uv),_BumpScale) : half3(0,0,1); s.occlusion=ao; s.emission=(_EmissionActive>0.5 ? SAMPLE_TEXTURE2D(_EmissionMap,sampler_EmissionMap,i.uv).rgb : half3(1,1,1))*_EmissionColor.rgb; s.alpha=1; s.clearCoatMask=_ClearCoatMask; s.clearCoatSmoothness=1-_CoatRoughness;
 d=(InputData)0; d.positionWS=i.positionWS; d.positionCS=i.positionCS; half3 n=normalize(i.normalWS); half3 t=normalize(i.tangentWS.xyz); d.normalWS=NormalizeNormalPerPixel(TransformTangentToWorld(s.normalTS,half3x3(t,cross(n,t)*i.tangentWS.w,n))); d.viewDirectionWS=GetWorldSpaceNormalizeViewDir(i.positionWS);
 #if defined(_MAIN_LIGHT_SHADOWS_SCREEN)
 d.shadowCoord=ComputeScreenPos(TransformWorldToHClip(i.positionWS));
 #else
 d.shadowCoord=TransformWorldToShadowCoord(i.positionWS);
 #endif
 d.fogCoord=i.fogVertex.x; d.vertexLighting=i.fogVertex.yzw; d.bakedGI=SAMPLE_GI(i.lightmapUV,i.vertexSH,d.normalWS); d.normalizedScreenSpaceUV=GetNormalizedScreenSpaceUV(i.positionCS); d.shadowMask=SAMPLE_SHADOWMASK(i.lightmapUV); }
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
 UsePass "Universal Render Pipeline/Lit/DepthOnly"
 UsePass "Universal Render Pipeline/Lit/DepthNormals"
 UsePass "Universal Render Pipeline/Lit/Meta"
 }
 FallBack Off
 CustomEditor "ByKush.OpenPBRInspector"
}
