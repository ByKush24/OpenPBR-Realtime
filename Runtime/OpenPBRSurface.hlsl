#ifndef BYKUSH_OPENPBR_SURFACE_INCLUDED
#define BYKUSH_OPENPBR_SURFACE_INCLUDED
 TEXTURE2D(_BaseMap); SAMPLER(sampler_BaseMap);
 TEXTURE2D(_MetallicGlossMap); SAMPLER(sampler_MetallicGlossMap);
 TEXTURE2D(_RoughnessMap); SAMPLER(sampler_RoughnessMap);
 TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
 TEXTURE2D(_OcclusionMap); SAMPLER(sampler_OcclusionMap);
 TEXTURE2D(_EmissionMap); SAMPLER(sampler_EmissionMap);
 TEXTURE2D(_PackedMap); SAMPLER(sampler_PackedMap);
 CBUFFER_START(UnityPerMaterial)
 float4 _BaseMap_ST, _MetallicGlossMap_ST, _RoughnessMap_ST, _BumpMap_ST, _OcclusionMap_ST, _EmissionMap_ST, _PackedMap_ST; half4 _BaseColor, _EmissionColor;
 half _Metallic, _MetalMapWeight, _Roughness, _RoughnessSource, _SpecularIOR, _SpecularWeight, _BumpScale, _OcclusionStrength, _ClearCoatMask, _CoatRoughness, _Cutoff;
 half _BaseActive,_MetalActive,_RoughActive,_NormalActive,_AOActive,_EmissionActive;
 half _PackedAO,_PackedRough,_PackedMetal,_PackedAOInvert,_PackedRoughInvert,_PackedMetalInvert;
 half _RoughnessChannel, _RoughnessInvert, _MetalnessChannel, _OcclusionChannel, _SpecularAA, _SurfaceDebug;

 CBUFFER_END
 half PackedChannel(half4 v,half c,half inv){half x=c<0.5?v.r:c<1.5?v.g:c<2.5?v.b:v.a;return lerp(x,1-x,inv);}
 struct Attributes { float4 positionOS:POSITION; float3 normalOS:NORMAL; float4 tangentOS:TANGENT; float2 uv:TEXCOORD0; float2 lightmapUV:TEXCOORD1; UNITY_VERTEX_INPUT_INSTANCE_ID };
 struct Varyings { float4 positionCS:SV_POSITION; float2 uv:TEXCOORD0; float3 positionWS:TEXCOORD1; half3 normalWS:TEXCOORD2; half4 tangentWS:TEXCOORD3; DECLARE_LIGHTMAP_OR_SH(lightmapUV, vertexSH, 4); half4 fogVertex:TEXCOORD5; UNITY_VERTEX_INPUT_INSTANCE_ID UNITY_VERTEX_OUTPUT_STEREO };
 Varyings Vert(Attributes v) { Varyings o=(Varyings)0; UNITY_SETUP_INSTANCE_ID(v); UNITY_TRANSFER_INSTANCE_ID(v,o); UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o); VertexPositionInputs p=GetVertexPositionInputs(v.positionOS.xyz); VertexNormalInputs n=GetVertexNormalInputs(v.normalOS,v.tangentOS); o.positionCS=p.positionCS; o.positionWS=p.positionWS; o.normalWS=n.normalWS; o.tangentWS=half4(n.tangentWS,v.tangentOS.w*GetOddNegativeScale()); o.uv=v.uv; OUTPUT_LIGHTMAP_UV(v.lightmapUV,unity_LightmapST,o.lightmapUV); OUTPUT_SH(o.normalWS,o.vertexSH); o.fogVertex=half4(ComputeFogFactor(p.positionCS.z),VertexLighting(p.positionWS,n.normalWS)); return o; }
 void EvaluateSurface(float2 uv, out SurfaceData s) { half4 base=(_BaseActive>0.5 ? SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,TRANSFORM_TEX(uv,_BaseMap)) : half4(1,1,1,1))*_BaseColor;
 #if defined(_ALPHATEST_ON)
 clip(base.a-_Cutoff);
 #endif
 half m,r,ao;
 #if defined(_OPENPBR_PACKED)
 half4 packed=SAMPLE_TEXTURE2D(_PackedMap,sampler_PackedMap,TRANSFORM_TEX(uv,_PackedMap));
 m=_MetalActive>0.5?PackedChannel(packed,_PackedMetal,_PackedMetalInvert):_Metallic;
 r=_RoughActive>0.5?PackedChannel(packed,_PackedRough,_PackedRoughInvert):_Roughness;
 ao=_AOActive>0.5?lerp(1,PackedChannel(packed,_PackedAO,_PackedAOInvert),_OcclusionStrength):1;
 #else
 half4 metalTex=half4(1,1,1,1); if(_MetalActive>0.5 || (_RoughActive>0.5 && _RoughnessSource>1.5 && _RoughnessSource<2.5)) metalTex=SAMPLE_TEXTURE2D(_MetallicGlossMap,sampler_MetallicGlossMap,TRANSFORM_TEX(uv,_MetallicGlossMap)); m=saturate(_MetalActive>0.5 ? PackedChannel(metalTex,_MetalnessChannel,0) : _Metallic); r=_Roughness; if(_RoughActive>0.5) { if(_RoughnessSource>2.5) r=1-SAMPLE_TEXTURE2D(_BaseMap,sampler_BaseMap,TRANSFORM_TEX(uv,_BaseMap)).a*(1-_Roughness); else if(_RoughnessSource>1.5) r=1-metalTex.a*(1-_Roughness); else r=PackedChannel(SAMPLE_TEXTURE2D(_RoughnessMap,sampler_RoughnessMap,TRANSFORM_TEX(uv,_RoughnessMap)),_RoughnessChannel,_RoughnessInvert); }
 ao=_AOActive>0.5 ? lerp(1,PackedChannel(SAMPLE_TEXTURE2D(_OcclusionMap,sampler_OcclusionMap,TRANSFORM_TEX(uv,_OcclusionMap)),_OcclusionChannel,0),_OcclusionStrength) : 1;
 #endif
 m=saturate(m); r=saturate(r); ao=saturate(ao); half f=(_SpecularIOR-1)/(_SpecularIOR+1); half f0=f*f*saturate(_SpecularWeight);
 s=(SurfaceData)0; s.albedo=base.rgb*(1-m); s.specular=lerp(f0.xxx,base.rgb,m); s.smoothness=1-r; s.normalTS=_NormalActive>0.5 ? UnpackNormalScale(SAMPLE_TEXTURE2D(_BumpMap,sampler_BumpMap,TRANSFORM_TEX(uv,_BumpMap)),_BumpScale) : half3(0,0,1); s.occlusion=ao; s.emission=(_EmissionActive>0.5 ? SAMPLE_TEXTURE2D(_EmissionMap,sampler_EmissionMap,TRANSFORM_TEX(uv,_EmissionMap)).rgb : half3(1,1,1))*_EmissionColor.rgb; s.alpha=1; s.clearCoatMask=_ClearCoatMask; s.clearCoatSmoothness=1-_CoatRoughness;
 }
 void BuildSurface(Varyings i, out SurfaceData s, out InputData d) {
 UNITY_SETUP_INSTANCE_ID(i); UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
 EvaluateSurface(i.uv,s);
 float r=1-s.smoothness;
 d=(InputData)0; d.positionWS=i.positionWS; d.positionCS=i.positionCS; half3 n=normalize(i.normalWS); half3 t=normalize(i.tangentWS.xyz); d.normalWS=NormalizeNormalPerPixel(TransformTangentToWorld(s.normalTS,half3x3(t,cross(n,t)*i.tangentWS.w,n))); d.viewDirectionWS=GetWorldSpaceNormalizeViewDir(i.positionWS);
 // Normal variance broadens the GGX lobe only when explicitly enabled.
 // Authored perceptual roughness remains the lower bound.
 if (_SpecularAA > 0.5) {
     float3 dx=ddx((float3)d.normalWS), dy=ddy((float3)d.normalWS);
     float variance=min(0.25,0.125*(dot(dx,dx)+dot(dy,dy)));
     float alpha=(float)r*r;
     s.smoothness=1-sqrt(sqrt(saturate(alpha*alpha+variance)));
 }

 #if defined(_MAIN_LIGHT_SHADOWS_SCREEN)
 d.shadowCoord=ComputeScreenPos(TransformWorldToHClip(i.positionWS));
 #else
 d.shadowCoord=TransformWorldToShadowCoord(i.positionWS);
 #endif
 d.fogCoord=i.fogVertex.x; d.vertexLighting=i.fogVertex.yzw; d.bakedGI=SAMPLE_GI(i.lightmapUV,i.vertexSH,d.normalWS); d.normalizedScreenSpaceUV=GetNormalizedScreenSpaceUV(i.positionCS); d.shadowMask=SAMPLE_SHADOWMASK(i.lightmapUV); }

 half3 OpenPBRDebugColor(SurfaceData s)
 {
    if(_SurfaceDebug<1.5) return (1-s.smoothness).xxx;
    if(_SurfaceDebug<2.5) return s.specular;
    if(_SurfaceDebug<3.5) return s.occlusion.xxx;
    return s.normalTS*0.5+0.5;
 }
#endif
