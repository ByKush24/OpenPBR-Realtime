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
 if(m.GetFloat("_MapSchema")<.5f){if(m.GetFloat("_RoughnessSource")<.5f){m.SetFloat("_RoughnessSource",1);if(!Has(m,"_RoughnessMap") && m.GetFloat("_RoughMode")==0)m.SetFloat("_RoughMode",2);}m.SetFloat("_MapSchema",1);}
 bool packed=m.GetFloat("_PackingMode")>.5f; if(packed)m.EnableKeyword("_OPENPBR_PACKED");else m.DisableKeyword("_OPENPBR_PACKED"); if(m.GetFloat("_PackingMode")==1){m.SetFloat("_PackedAO",0);m.SetFloat("_PackedRough",1);m.SetFloat("_PackedMetal",2);m.SetFloat("_PackedAOInvert",0);m.SetFloat("_PackedRoughInvert",0);m.SetFloat("_PackedMetalInvert",0);}
 for(int i=0;i<groups.Length;i++){string map=maps[i];if(i==2){float src=m.GetFloat("_RoughnessSource");if(src>2.5f)map="_BaseMap";else if(src>1.5f)map="_MetallicGlossMap";}if(packed&&(i==1||i==2||i==4))map="_PackedMap";float mode=m.GetFloat("_"+groups[i]+"Mode");m.SetFloat("_"+groups[i]+"Active",mode==1||(mode==0&&Has(m,map))?1:0);}
 if(m.HasProperty("_ReceiveShadows")){if(m.GetFloat("_ReceiveShadows")<.5f)m.EnableKeyword("_RECEIVE_SHADOWS_OFF");else m.DisableKeyword("_RECEIVE_SHADOWS_OFF");}
 m.SetShaderPassEnabled("GBuffer",true); m.SetShaderPassEnabled("ForwardLit",true); bool clip=m.GetFloat("_AlphaClip")>.5f;if(clip)m.EnableKeyword("_ALPHATEST_ON");else m.DisableKeyword("_ALPHATEST_ON");m.renderQueue=clip?2450:2000;m.SetOverrideTag("RenderType",clip?"TransparentCutout":"Opaque");if(m.GetFloat("_NormalActive")>.5f)m.EnableKeyword("_NORMALMAP");else m.DisableKeyword("_NORMALMAP");
 }
 public override void ValidateMaterial(Material m){Sync(m);}
 public override void OnGUI(MaterialEditor editor,MaterialProperty[] props){
 EditorGUILayout.HelpBox("Auto uses assigned textures. Disabled retains textures and uses scalar values. Separate metalness and roughness maps supply absolute values.",MessageType.Info);
 var packing=FindProperty("_PackingMode",props);
 EditorGUI.showMixedValue=packing.hasMixedValue;EditorGUI.BeginChangeCheck();int pack=EditorGUILayout.Popup("Surface Texture Layout",(int)packing.floatValue,new[]{"Separate textures","ORM (glTF)","Custom packed"});if(EditorGUI.EndChangeCheck()){editor.RegisterPropertyChangeUndo("Surface Texture Layout");packing.floatValue=pack;}EditorGUI.showMixedValue=false;
 if(pack>0){var pm=FindProperty("_PackedMap",props);editor.TexturePropertySingleLine(new GUIContent("Packed Surface Map"),pm);if(pm.textureValue){var ti=AssetImporter.GetAtPath(AssetDatabase.GetAssetPath(pm.textureValue)) as TextureImporter;if(ti!=null&&ti.sRGBTexture)EditorGUILayout.HelpBox("Packed maps must have sRGB disabled.",MessageType.Warning);}
 if(pack==1)EditorGUILayout.LabelField("Channels","R: AO / G: Roughness / B: Metalness");
 else foreach(var pair in new[]{new[]{"AO","Occlusion"},new[]{"Rough","Roughness"},new[]{"Metal","Metalness"}}){var ch=FindProperty("_Packed"+pair[0],props);var inv=FindProperty("_Packed"+pair[0]+"Invert",props);EditorGUI.BeginChangeCheck();int c=EditorGUILayout.Popup(pair[1]+" Channel",(int)ch.floatValue,new[]{"R","G","B","A"});if(EditorGUI.EndChangeCheck()){editor.RegisterPropertyChangeUndo("Packed Channel");ch.floatValue=c;}EditorGUI.BeginChangeCheck();bool flip=EditorGUILayout.Toggle("Invert "+pair[1],inv.floatValue>.5f);if(EditorGUI.EndChangeCheck()){editor.RegisterPropertyChangeUndo("Invert Channel");inv.floatValue=flip?1:0;}}
 }
 string[][] fields={new[]{"_BaseMap","_BaseColor"},new[]{"_MetallicGlossMap","_MetalnessChannel","_Metallic"},new[]{"_RoughnessSource","_RoughnessMap","_RoughnessChannel","_RoughnessInvert","_Roughness","_SpecularIOR","_SpecularWeight","_SpecularAA"},new[]{"_BumpMap","_BumpScale"},new[]{"_OcclusionMap","_OcclusionChannel","_OcclusionStrength"},new[]{"_EmissionMap","_EmissionColor"}};
 string[] labels={"Base Color","Metalness","Specular / Roughness","Normal","Ambient Occlusion","Emission"};
 for(int i=0;i<groups.Length;i++){fold[i]=EditorGUILayout.Foldout(fold[i],labels[i],true);if(!fold[i])continue;EditorGUI.indentLevel++;var mode=FindProperty("_"+groups[i]+"Mode",props);EditorGUI.showMixedValue=mode.hasMixedValue;EditorGUI.BeginChangeCheck();int value=EditorGUILayout.Popup("Texture Usage",(int)mode.floatValue,modes);if(EditorGUI.EndChangeCheck()){editor.RegisterPropertyChangeUndo("Texture Usage");mode.floatValue=value;}EditorGUI.showMixedValue=false;foreach(string field in fields[i]){if(pack>0&&(field=="_MetallicGlossMap"||field=="_RoughnessSource"||field=="_RoughnessMap"||field=="_OcclusionMap"||field=="_RoughnessChannel"||field=="_RoughnessInvert"||field=="_MetalnessChannel"||field=="_OcclusionChannel"))continue;if((field=="_RoughnessChannel"||field=="_RoughnessInvert")&&FindProperty("_RoughnessSource",props).floatValue>1.5f)continue;var prop=FindProperty(field,props);editor.ShaderProperty(prop,prop.displayName);if(field=="_MetallicGlossMap"||field=="_RoughnessMap"||field=="_OcclusionMap"){var tex=prop.textureValue;var importer=tex?AssetImporter.GetAtPath(AssetDatabase.GetAssetPath(tex)) as TextureImporter:null;if(importer!=null&&importer.sRGBTexture)EditorGUILayout.HelpBox(prop.displayName+" is a data map; disable sRGB.",MessageType.Warning);}}EditorGUI.indentLevel--;}
 foreach(string field in new[]{"_ClearCoatMask","_CoatRoughness","_AlphaClip","_Cutoff","_Cull","_ReceiveShadows","_SurfaceDebug"}){var prop=FindProperty(field,props);editor.ShaderProperty(prop,prop.displayName);}editor.EnableInstancingField();editor.DoubleSidedGIField();foreach(var obj in editor.targets)Sync((Material)obj);
 }
}
public static class OpenPBRConverter
{
    private const string ShaderName = "ByKush/OpenPBR Realtime";

    [MenuItem("Tools/OpenPBR/Refresh All Material Map Modes")]
    static void Refresh()
    {
        foreach (string id in AssetDatabase.FindAssets("t:Material", new[]{"Assets"}))
        {
            var m = AssetDatabase.LoadAssetAtPath<Material>(AssetDatabase.GUIDToAssetPath(id));
            if (m && m.shader && m.shader.name == ShaderName)
            {
                Undo.RecordObject(m, "Refresh OpenPBR Maps");
                OpenPBRInspector.Sync(m);
                EditorUtility.SetDirty(m);
            }
        }
        AssetDatabase.SaveAssets();
    }

    static string ConvertedName(string name)
    {
        // Replace complete pipeline name tokens, preserving surrounding separators.
        string result = System.Text.RegularExpressions.Regex.Replace(name,
            @"(?<![A-Za-z0-9])(?:HDRP|URP)(?![A-Za-z0-9])",
            "OpenPBR", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
        if (!System.Text.RegularExpressions.Regex.IsMatch(result,
            @"(?<![A-Za-z0-9])OpenPBR(?![A-Za-z0-9])",
            System.Text.RegularExpressions.RegexOptions.IgnoreCase))
            result += "_OpenPBR";
        return result;
    }

    static string Find(Material m, params string[] names)
    {
        foreach (string n in names) if (m.HasProperty(n)) return n;
        return null;
    }
    static float F(Material m, float fallback, params string[] names)
    {
        var n = Find(m, names);
        return n == null ? fallback : m.GetFloat(n);
    }
    static void Tex(Material a, Material b, string dst, params string[] names)
    {
        var n = Find(a, names);
        if (n == null || a.GetTexture(n) == null) return;
        b.SetTexture(dst, a.GetTexture(n));
        b.SetTextureScale(dst, a.GetTextureScale(n));
        b.SetTextureOffset(dst, a.GetTextureOffset(n));
    }
    static void Col(Material a, Material b, string dst, params string[] names)
    {
        var n = Find(a, names);
        if (n != null) b.SetColor(dst, a.GetColor(n));
    }

    [MenuItem("Tools/OpenPBR/Convert Selected Materials (Copies)")]
    static void ConvertCopies() { Convert(false); }

    [MenuItem("Tools/OpenPBR/Convert Selected Materials (In Place)")]
    static void ConvertInPlace() { Convert(true); }

    static void Convert(bool inPlace)
    {
        var shader = Shader.Find(ShaderName);
        if (!shader) { Debug.LogError("OpenPBR shader missing"); return; }
        var selected = Selection.GetFiltered<Material>(SelectionMode.DeepAssets);
        int count = 0, skipped = 0;
        foreach (var a in selected)
        {
            if (!a || !a.shader) { skipped++; continue; }
            string sn = a.shader.name;
            if (sn == ShaderName) { skipped++; continue; }
            bool urp = sn == "Universal Render Pipeline/Lit";
            bool aut = sn.ToLowerInvariant().Contains("autodesk") || sn.ToLowerInvariant().Contains("interactive");
            if (!urp && !aut)
            {
                Debug.LogWarning("OpenPBR: unsupported source shader " + sn + " on " + a.name);
                skipped++; continue;
            }
            if (F(a,0,"_Surface","_Mode") > 0.5f || (urp && F(a,1,"_WorkflowMode") < 0.5f))
            {
                Debug.LogWarning("OpenPBR: skipped unsupported surface or specular workflow: " + a.name);
                skipped++; continue;
            }
            string path = AssetDatabase.GetAssetPath(a);
            if (inPlace && (!path.StartsWith("Assets/") ||
                !path.EndsWith(".mat", System.StringComparison.OrdinalIgnoreCase) ||
                !AssetDatabase.IsMainAsset(a) || !AssetDatabase.IsOpenForEdit(a)))
            {
                Debug.LogWarning("OpenPBR: in-place conversion requires a writable standalone .mat asset: " + a.name);
                skipped++; continue;
            }
            string dir = path.StartsWith("Assets/") ? Path.GetDirectoryName(path).Replace('\\','/') : "Assets";
            string name = ConvertedName(inPlace ? Path.GetFileNameWithoutExtension(path) : a.name);
            var b = new Material(shader);
            try
            {
                Col(a,b,"_BaseColor","_BaseColor","_Color");
                Tex(a,b,"_BaseMap","_BaseMap","_MainTex");
                Tex(a,b,"_BumpMap","_BumpMap","_NormalMap");
                b.SetFloat("_BumpScale",F(a,1,"_BumpScale"));
                Tex(a,b,"_OcclusionMap","_OcclusionMap","_AOMap");
                b.SetFloat("_OcclusionStrength",F(a,1,"_OcclusionStrength"));
                Tex(a,b,"_EmissionMap","_EmissionMap");
                Col(a,b,"_EmissionColor","_EmissionColor");
                if (urp && !a.IsKeywordEnabled("_EMISSION")) b.SetColor("_EmissionColor",Color.black);
                var metal = Find(a,"_MetallicGlossMap","_MetallicMap","_MetalnessMap");
                bool mapped = metal != null && a.GetTexture(metal) != null && (!urp || a.IsKeywordEnabled("_METALLICSPECGLOSSMAP"));
                if (mapped)
                {
                    Tex(a,b,"_MetallicGlossMap",metal);
                    b.SetFloat("_MetalMapWeight",1);
                }
                b.SetFloat("_Metallic",mapped && urp ? 1 : F(a,0,"_Metallic","_Metalness"));
                if (urp)
                {
                    b.SetFloat("_Roughness",1-F(a,.5f,"_Smoothness"));
                    bool baseAlpha = F(a,0,"_SmoothnessTextureChannel") > .5f;
                    b.SetFloat("_RoughnessSource",baseAlpha?3:mapped?2:1);
                    b.SetFloat("_RoughMode",baseAlpha||mapped?1:2);
                    b.SetFloat("_MetalMode",mapped?1:2);
                    // URP Lit samples its surface maps using the base UV transform.
                    foreach (string map in new[]{"_MetallicGlossMap","_BumpMap","_OcclusionMap","_EmissionMap"})
                    {
                        b.SetTextureScale(map,b.GetTextureScale("_BaseMap"));
                        b.SetTextureOffset(map,b.GetTextureOffset("_BaseMap"));
                    }
                }
                else
                {
                    b.SetFloat("_Roughness",F(a,.5f,"_Roughness"));
                    var rough = Find(a,"_RoughnessMap","_RoughnessTex");
                    if (rough != null && a.GetTexture(rough) != null)
                    {
                        Tex(a,b,"_RoughnessMap",rough);
                        b.SetFloat("_RoughnessSource",1);
                    }
                    Debug.LogWarning("Autodesk mapping is heuristic; verify texture channels and scalar values: "+a.name);
                }
                b.SetFloat("_Cull",F(a,2,"_Cull"));
                bool clip = F(a,0,"_AlphaClip") > .5f || a.IsKeywordEnabled("_ALPHATEST_ON");
                b.SetFloat("_AlphaClip",clip?1:0);
                b.SetFloat("_Cutoff",F(a,.5f,"_Cutoff"));
                b.SetFloat("_ReceiveShadows",F(a,1,"_ReceiveShadows"));
                if (b.GetFloat("_ReceiveShadows") < .5f) b.EnableKeyword("_RECEIVE_SHADOWS_OFF");
                b.enableInstancing = a.enableInstancing;
                b.doubleSidedGI = a.doubleSidedGI;
                b.globalIlluminationFlags = a.globalIlluminationFlags;
                OpenPBRInspector.Sync(b);

                if (inPlace)
                {
                    // Rename through AssetDatabase, never delete or recreate the original.
                    string desiredPath = dir+"/"+name+".mat";
                    if (desiredPath != path)
                    {
                        string destination = AssetDatabase.GenerateUniqueAssetPath(desiredPath);
                        string error = AssetDatabase.RenameAsset(path,Path.GetFileNameWithoutExtension(destination));
                        if (!string.IsNullOrEmpty(error))
                        {
                            Debug.LogWarning("OpenPBR: rename failed; material unchanged: "+error);
                            skipped++; continue;
                        }
                    }
                    b.name = Path.GetFileNameWithoutExtension(AssetDatabase.GetAssetPath(a));
                    b.hideFlags = a.hideFlags;
                    Undo.RegisterCompleteObjectUndo(a,"Convert Material to OpenPBR");
                    EditorUtility.CopySerialized(b,a);
                    EditorUtility.SetDirty(a);
                }
                else
                {
                    string destination = AssetDatabase.GenerateUniqueAssetPath(dir+"/"+name+".mat");
                    b.name = Path.GetFileNameWithoutExtension(destination);
                    AssetDatabase.CreateAsset(b,destination);
                    b = null; // AssetDatabase owns the created material.
                }
                count++;
            }
            finally
            {
                if (b != null) Object.DestroyImmediate(b);
            }
        }
        AssetDatabase.SaveAssets();
        Debug.Log("OpenPBR: "+count+(inPlace?" converted in place":" copies created")+"; "+skipped+" skipped.");
    }
}
}
