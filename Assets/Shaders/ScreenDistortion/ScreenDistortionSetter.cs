using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Serialization;

public class ScreenDistortionSetter : MonoBehaviour
{
    [SerializeField] private Material _material;
    [SerializeField] private float _distortionRange;
    [SerializeField] private float _distortionAmount;

    private Material _materialInstance;

    private void Awake()
    {
        _materialInstance = new Material(_material);
        _materialInstance.SetFloat("_Aspect", (float)Screen.height / Screen.width);
    }

    void OnRenderImage(RenderTexture src, RenderTexture dest)
    {
        _materialInstance.SetFloat("_DistortionRange", _distortionRange);
        _materialInstance.SetFloat("_DistortionAmount", _distortionAmount);

        Graphics.Blit(src, dest, _materialInstance);
    }
}
