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

#endif
