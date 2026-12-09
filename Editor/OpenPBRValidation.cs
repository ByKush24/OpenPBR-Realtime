using UnityEditor;
using UnityEngine;

namespace ByKush
{
    public static class OpenPBRValidation
    {
        [MenuItem("Tools/OpenPBR/Create Material Validation Grid")]
        private static void CreateGrid()
        {
            var shader=Shader.Find("ByKush/OpenPBR Realtime");
            if (!shader) { Debug.LogError("OpenPBR shader not found."); return; }
            string folder=AssetDatabase.GenerateUniqueAssetPath("Assets/OpenPBRValidation");
            AssetDatabase.CreateFolder("Assets",System.IO.Path.GetFileName(folder));
            var root=new GameObject("OpenPBR Validation Grid");
            Undo.RegisterCreatedObjectUndo(root,"Create OpenPBR Validation Grid");
            if (SceneView.lastActiveSceneView != null) root.transform.position=SceneView.lastActiveSceneView.pivot;
            for (int row=0;row<2;row++)
            for (int col=0;col<6;col++)
            {
                float roughness=col/5f;
                var m=new Material(shader);
                m.SetColor("_BaseColor",new Color(.65f,.65f,.65f,1));
                m.SetFloat("_Metallic",row);
                m.SetFloat("_MetalMode",2);
                m.SetFloat("_Roughness",roughness);
                m.SetFloat("_RoughMode",2);
                m.name=(row==0?"Dielectric":"Metal")+" Roughness "+roughness.ToString("0.0",System.Globalization.CultureInfo.InvariantCulture);
                OpenPBRInspector.Sync(m);
                AssetDatabase.CreateAsset(m,folder+"/"+m.name+".mat");
                var go=GameObject.CreatePrimitive(PrimitiveType.Sphere);
                Undo.RegisterCreatedObjectUndo(go,"Create validation sphere");
                go.name=m.name; go.transform.SetParent(root.transform,false);
                go.transform.localPosition=new Vector3(col*1.35f,0.5f+row*1.35f,0);
                go.GetComponent<Renderer>().sharedMaterial=m;
            }
            // Linear data texture: R rises, G falls, B holds 0.5, A holds 1.
            var tex=new Texture2D(256,4,TextureFormat.RGBA32,false,true);
            tex.name="Linear Channel Ramp"; tex.wrapMode=TextureWrapMode.Clamp;
            var pixels=new Color[256*4];
            for(int y=0;y<4;y++) for(int x=0;x<256;x++)
            { float u=x/255f; pixels[y*256+x]=new Color(u,1-u,.5f,1); }
            tex.SetPixels(pixels); tex.Apply(false,false);
            AssetDatabase.CreateAsset(tex,folder+"/LinearChannelRamp.asset");
            var mapped=new Material(shader);
            mapped.name="Texture Roughness Ramp";
            mapped.SetColor("_BaseColor",new Color(.65f,.65f,.65f,1));
            mapped.SetFloat("_Metallic",1);
            mapped.SetFloat("_MetalMode",2);
            mapped.SetFloat("_RoughnessSource",1);
            mapped.SetFloat("_RoughMode",1);
            mapped.SetTexture("_RoughnessMap",tex);
            OpenPBRInspector.Sync(mapped);
            AssetDatabase.CreateAsset(mapped,folder+"/Texture Roughness Ramp.mat");
            var sphere=GameObject.CreatePrimitive(PrimitiveType.Sphere);
            Undo.RegisterCreatedObjectUndo(sphere,"Create validation ramp");
            sphere.name=mapped.name; sphere.transform.SetParent(root.transform,false);
            sphere.transform.localPosition=new Vector3(2*1.35f,.5f+2*1.35f,0);
            sphere.GetComponent<Renderer>().sharedMaterial=mapped;
            AssetDatabase.SaveAssets();
            Selection.activeGameObject=root;
            Debug.Log("OpenPBR: validation grid created with 12 scalar materials and one linear texture ramp.");
        }
    }
}
