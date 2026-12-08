using UnityEngine;
using UnityEditor;
using System.IO;
namespace ByKush {
public class OpenPBRInspector : ShaderGUI {
 static readonly string[] modes={"Auto","Enabled","Disabled"};
 static readonly string[] groups={"Base","Metal","Rough","Normal","AO","Emission"};
 static readonly string[] maps={"_BaseMap","_MetallicGlossMap","_RoughnessMap","_BumpMap","_OcclusionMap","_EmissionMap"};
 static readonly bool[] fold={true,true,true,true,true,true};
 static bool Has(Material m,string p){var t=m.GetTexture(p);return t && !string.IsNullOrEmpty(AssetDatabase.GetAssetPath(t));}
 public static void Sync(Material m){
 if(m.GetFloat("_MapSchema")<.5f){if(m.GetFloat("_RoughnessSource")<.5f)m.SetFloat("_RoughnessSource",1);m.SetFloat("_MapSchema",1);}
 for(int i=0;i<groups.Length;i++){string map=maps[i];if(i==2){float src=m.GetFloat("_RoughnessSource");if(src>2.5f)map="_BaseMap";else if(src>1.5f)map="_MetallicGlossMap";}float mode=m.GetFloat("_"+groups[i]+"Mode");m.SetFloat("_"+groups[i]+"Active",mode==1||(mode==0&&Has(m,map))?1:0);}
 bool clip=m.GetFloat("_AlphaClip")>.5f;if(clip)m.EnableKeyword("_ALPHATEST_ON");else m.DisableKeyword("_ALPHATEST_ON");m.renderQueue=clip?2450:2000;m.SetOverrideTag("RenderType",clip?"TransparentCutout":"Opaque");if(m.GetFloat("_NormalActive")>.5f)m.EnableKeyword("_NORMALMAP");else m.DisableKeyword("_NORMALMAP");
 }
 public override void ValidateMaterial(Material m){Sync(m);}
 public override void OnGUI(MaterialEditor editor,MaterialProperty[] props){
 EditorGUILayout.HelpBox("Auto uses assigned textures. Disabled retains textures and uses scalar values. Separate metalness and roughness maps supply absolute values.",MessageType.Info);
 string[][] fields={new[]{"_BaseMap","_BaseColor"},new[]{"_MetallicGlossMap","_Metallic"},new[]{"_RoughnessSource","_RoughnessMap","_Roughness","_SpecularIOR","_SpecularWeight"},new[]{"_BumpMap","_BumpScale"},new[]{"_OcclusionMap","_OcclusionStrength"},new[]{"_EmissionMap","_EmissionColor"}};
 string[] labels={"Base Color","Metalness","Specular / Roughness","Normal","Ambient Occlusion","Emission"};
 for(int i=0;i<groups.Length;i++){fold[i]=EditorGUILayout.Foldout(fold[i],labels[i],true);if(!fold[i])continue;EditorGUI.indentLevel++;var mode=FindProperty("_"+groups[i]+"Mode",props);EditorGUI.showMixedValue=mode.hasMixedValue;EditorGUI.BeginChangeCheck();int value=EditorGUILayout.Popup("Texture Usage",(int)mode.floatValue,modes);if(EditorGUI.EndChangeCheck()){editor.RegisterPropertyChangeUndo("Texture Usage");mode.floatValue=value;}EditorGUI.showMixedValue=false;foreach(string field in fields[i]){var prop=FindProperty(field,props);editor.ShaderProperty(prop,prop.displayName);}EditorGUI.indentLevel--;}
 foreach(string field in new[]{"_ClearCoatMask","_CoatRoughness","_AlphaClip","_Cutoff","_Cull"}){var prop=FindProperty(field,props);editor.ShaderProperty(prop,prop.displayName);}editor.EnableInstancingField();editor.DoubleSidedGIField();foreach(var obj in editor.targets)Sync((Material)obj);
 }
}
public static class OpenPBRConverter {
 [MenuItem("Tools/OpenPBR/Refresh All Material Map Modes")]
 static void Refresh(){foreach(string id in AssetDatabase.FindAssets("t:Material",new[]{"Assets"})){var m=AssetDatabase.LoadAssetAtPath<Material>(AssetDatabase.GUIDToAssetPath(id));if(m && m.shader.name=="ByKush/OpenPBR Realtime"){Undo.RecordObject(m,"Refresh OpenPBR Maps");OpenPBRInspector.Sync(m);EditorUtility.SetDirty(m);}}AssetDatabase.SaveAssets();}

 static string Find(Material m, params string[] names) {foreach(string n in names)if(m.HasProperty(n))return n;return null;}
 static float F(Material m,float fallback,params string[] names){var n=Find(m,names);return n==null?fallback:m.GetFloat(n);}
 static void Tex(Material a,Material b,string dst,params string[] names){var n=Find(a,names);if(n!=null && a.GetTexture(n)!=null)b.SetTexture(dst,a.GetTexture(n));}
 static void Col(Material a,Material b,string dst,params string[] names){var n=Find(a,names);if(n!=null)b.SetColor(dst,a.GetColor(n));}
 [MenuItem("Tools/OpenPBR/Convert Selected Materials (Copies)")]
 static void Convert(){var shader=Shader.Find("ByKush/OpenPBR Realtime");if(!shader){Debug.LogError("OpenPBR shader missing");return;}int count=0;foreach(var a in Selection.GetFiltered<Material>(SelectionMode.DeepAssets)){string sn=a.shader.name;bool urp=sn=="Universal Render Pipeline/Lit";bool aut=sn.ToLowerInvariant().Contains("autodesk")||sn.ToLowerInvariant().Contains("interactive");if(!urp&&!aut)continue;if(F(a,0,"_Surface","_Mode")>0.5f){Debug.LogWarning("Skipped non-opaque material: "+a.name);continue;}if(urp&&F(a,1,"_WorkflowMode")<0.5f){Debug.LogWarning("Skipped specular workflow: "+a.name);continue;}var b=new Material(shader);Col(a,b,"_BaseColor","_BaseColor","_Color");Tex(a,b,"_BaseMap","_BaseMap","_MainTex");var baseProp=Find(a,"_BaseMap","_MainTex");if(baseProp!=null){b.SetTextureScale("_BaseMap",a.GetTextureScale(baseProp));b.SetTextureOffset("_BaseMap",a.GetTextureOffset(baseProp));}Tex(a,b,"_BumpMap","_BumpMap","_NormalMap");b.SetFloat("_BumpScale",F(a,1,"_BumpScale"));Tex(a,b,"_OcclusionMap","_OcclusionMap","_AOMap");b.SetFloat("_OcclusionStrength",F(a,1,"_OcclusionStrength"));Tex(a,b,"_EmissionMap","_EmissionMap");Col(a,b,"_EmissionColor","_EmissionColor");if(!a.IsKeywordEnabled("_EMISSION")&&urp)b.SetColor("_EmissionColor",Color.black);var metal=Find(a,"_MetallicGlossMap","_MetallicMap","_MetalnessMap");bool mapped=metal!=null&&a.GetTexture(metal)!=null&&(!urp||a.IsKeywordEnabled("_METALLICSPECGLOSSMAP"));if(mapped){b.SetTexture("_MetallicGlossMap",a.GetTexture(metal));b.SetFloat("_MetalMapWeight",1);}b.SetFloat("_Metallic",mapped&&urp?1:F(a,0,"_Metallic","_Metalness"));if(urp){b.SetFloat("_Roughness",1-F(a,.5f,"_Smoothness"));b.SetFloat("_RoughnessSource",F(a,0,"_SmoothnessTextureChannel")>.5f?3:mapped?2:0);}else{b.SetFloat("_Roughness",F(a,.5f,"_Roughness"));var rough=Find(a,"_RoughnessMap","_RoughnessTex");if(rough!=null&&a.GetTexture(rough)!=null){b.SetTexture("_RoughnessMap",a.GetTexture(rough));b.SetFloat("_RoughnessSource",1);}Debug.LogWarning("Autodesk mapping is heuristic; verify texture channels and scalar values: "+a.name);}b.SetFloat("_Cull",F(a,2,"_Cull"));bool clip=F(a,0,"_AlphaClip")>.5f||a.IsKeywordEnabled("_ALPHATEST_ON");b.SetFloat("_AlphaClip",clip?1:0);b.SetFloat("_Cutoff",F(a,.5f,"_Cutoff"));if(clip){b.EnableKeyword("_ALPHATEST_ON");b.renderQueue=2450;b.SetOverrideTag("RenderType","TransparentCutout");}if(b.GetTexture("_BumpMap"))b.EnableKeyword("_NORMALMAP");string path=AssetDatabase.GetAssetPath(a);string dir=path.StartsWith("Assets/")?Path.GetDirectoryName(path):"Assets";OpenPBRInspector.Sync(b);AssetDatabase.CreateAsset(b,AssetDatabase.GenerateUniqueAssetPath(dir+"/"+a.name+"_OpenPBR.mat"));count++;}AssetDatabase.SaveAssets();Debug.Log("OpenPBR created "+count+" copies. Original materials and renderers unchanged.");}
}
}
