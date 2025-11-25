using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[CreateAssetMenu(fileName = "SafeAreaData", menuName = "Meta/SafeAreaData")]
public class SafeAreaData : ScriptableObject
{
    [Range(0, 1)]
    public float topAnchorRate = 1;
    [Range(0, 1)]
    public float bottomAnchorRate = 1;
}
