
Shader "UI/Distortion Atlas"
{
    Properties
    {
    [HideInInspector]_MainTex("Sprite Texture", 2D) = "white" {}

    _DistortionUV_WaveX("_DistortionUV_WaveX", Range(0, 128)) = 10
    _DistortionUV_WaveY("DistortionUV_WaveY", Range(0, 128)) = 10
    _DistortionUV_DistanceX("DistortionUV_DistanceX", Range(0, 1)) = 0.3
    _DistortionUV_DistanceY("DistortionUV_DistanceY", Range(0, 1)) = 0.3
    _DistortionUV_Speed("DistortionUV_Speed", Range(-2, 4)) = 1
    _SpriteFade("SpriteFade", Range(0, 1)) = 1.0
    _EffectFade("EffectFade", Range(0, 1)) = 1.0

    // required for UI.Mask
    [HideInInspector]_StencilComp("Stencil Comparison", Float) = 8
    [HideInInspector]_Stencil("Stencil ID", Float) = 0
    [HideInInspector]_StencilOp("Stencil Operation", Float) = 0
    [HideInInspector]_StencilWriteMask("Stencil Write Mask", Float) = 255
    [HideInInspector]_StencilReadMask("Stencil Read Mask", Float) = 255
    [HideInInspector]_ColorMask("Color Mask", Float) = 15

    // Set From "AtlasVectorSetter"
	[HideInInspector] _AtlasInSpriteVector ("Atlas In Sprite Vector", Vector) = (0, 0, 0, 0)
    }

    SubShader
    {
        Tags
            {
                "Queue"="Transparent"
                "IgnoreProjector"="True"
                "RenderType"="Transparent"
                "PreviewType"="Plane"
                "CanUseSpriteAtlas"="True"
            }
        Cull Off
        Lighting Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        Blend SrcAlpha OneMinusSrcAlpha
        ColorMask [_ColorMask]

    // required for UI.Mask
    Stencil
    {
    Ref [_Stencil]
    Comp [_StencilComp]
    Pass [_StencilOp]
    ReadMask [_StencilReadMask]
    WriteMask [_StencilWriteMask]
    }

    Pass
    {
        Name "Default"
    CGPROGRAM
// Upgrade NOTE: excluded shader from DX11; has structs without semantics (struct v2f members distortionWave,distortionDistance)
#pragma exclude_renderers d3d11
        #pragma vertex vert
        #pragma fragment frag
        #pragma fragmentoption ARB_precision_hint_fastest

        #include "UnityCG.cginc"
        #include "UnityUI.cginc"

        #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
        #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

        struct appdata_t
        {
            float4 vertex   : POSITION;
            float4 color    : COLOR;
            float2 texcoord : TEXCOORD0;
            UNITY_VERTEX_INPUT_INSTANCE_ID            
        };

        struct v2f
        {
            float4 vertex   : SV_POSITION;
            fixed4 color    : COLOR;
            float2 texcoord  : TEXCOORD0;
            float4 worldPosition : TEXCOORD1;
            float4 distortion : TEXCOORD2;
            UNITY_VERTEX_OUTPUT_STEREO
        };

        sampler2D _MainTex;
        float4 _ClipRect;
        float4 _MainTex_ST;
		float4 _AtlasInSpriteVector;
        float _SpriteFade;
        float _DistortionUV_WaveX;
        float _DistortionUV_WaveY;
        float _DistortionUV_DistanceX;
        float _DistortionUV_DistanceY;
        float _DistortionUV_Speed;
        float _EffectFade;

        v2f vert(appdata_t v)
        {
            v2f OUT;
            UNITY_SETUP_INSTANCE_ID(v);
            UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);
            OUT.worldPosition = v.vertex;
            OUT.vertex = UnityObjectToClipPos(OUT.worldPosition);
			OUT.texcoord = v.texcoord;

            float2 rate = _AtlasInSpriteVector.zw - _AtlasInSpriteVector.xy;
            OUT.distortion.x = _DistortionUV_WaveX / rate.x;
            OUT.distortion.y = _DistortionUV_WaveY / rate.y;
            OUT.distortion.z = _DistortionUV_DistanceX * rate.x;
            OUT.distortion.w = _DistortionUV_DistanceY * rate.y;
            
            OUT.color = v.color;
            return OUT;
        }


        float2 DistortionUV(float2 p, float WaveX, float WaveY, float DistanceX, float DistanceY, float Speed)
        {
            Speed *=_Time*100;
            p.x= p.x+sin(p.y*WaveX + Speed)*DistanceX*0.1 * (p.y - _AtlasInSpriteVector.y) / (_AtlasInSpriteVector.w - _AtlasInSpriteVector.y) * _EffectFade;
            p.y= p.y+cos(p.x*WaveY + Speed)*DistanceY*0.1;
            
            return p;
        }

        float4 frag (v2f i) : COLOR
        {
            i.texcoord = DistortionUV(i.texcoord,i.distortion.x,i.distortion.y,i.distortion.z,i.distortion.w,_DistortionUV_Speed);

            i.texcoord = clamp(i.texcoord, _AtlasInSpriteVector.xy, _AtlasInSpriteVector.zw);
            
            float4 FinalResult = tex2D(_MainTex,i.texcoord);;

            FinalResult.rgb *= i.color.rgb;
            FinalResult.a = FinalResult.a * _SpriteFade * i.color.a;

            #ifdef UNITY_UI_CLIP_RECT
            FinalResult.a *= UnityGet2DClipping(i.worldPosition.xy, _ClipRect);
            #endif

            #ifdef UNITY_UI_ALPHACLIP
            clip (FinalResult.a - 0.001);
            #endif

            return FinalResult;
        }

    ENDCG
    }
    }
    Fallback "Sprites/Default"
}
