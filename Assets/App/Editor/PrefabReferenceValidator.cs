using System.Collections.Generic;
using UnityEditor;
using UnityEngine;

namespace Drone3.EditorTools
{
    public static class PrefabReferenceValidator
    {
        [MenuItem("Tools/Validation/Scan Prefab Component References")] 
        public static void Scan()
        {
            var guids = AssetDatabase.FindAssets("t:Prefab");
            int issues = 0;
            foreach (var guid in guids)
            {
                var path = AssetDatabase.GUIDToAssetPath(guid);
                var go = AssetDatabase.LoadAssetAtPath<GameObject>(path);
                if (!go) continue;
                var behaviours = go.GetComponentsInChildren<MonoBehaviour>(true);
                foreach (var mb in behaviours)
                {
                    if (!mb) continue;
                    var so = new SerializedObject(mb);
                    var it = so.GetIterator();
                    bool enterChildren = true;
                    while (it.NextVisible(enterChildren))
                    {
                        enterChildren = false;
                        if (it.propertyType != SerializedPropertyType.ObjectReference) continue;
                        var obj = it.objectReferenceValue;
                        if (!obj) continue;
                        // Flag: referencing a Component that is an asset (persistent) rather than a scene object or prefab GameObject
                        if (obj is Component && EditorUtility.IsPersistent(obj))
                        {
                            var comp = (Component)obj;
                            var apath = AssetDatabase.GetAssetPath(comp);
                            Debug.LogWarning($"[PrefabRefValidator] {path} -> field '{it.displayName}' references prefab component '{comp.GetType().Name}' in asset: {apath}", go);
                            issues++;
                        }
                    }
                }
            }
            if (issues == 0)
                Debug.Log("[PrefabRefValidator] No prefab-component serialized references found.");
            else
                Debug.LogWarning($"[PrefabRefValidator] Found {issues} potentially problematic references.");
        }
    }
}

