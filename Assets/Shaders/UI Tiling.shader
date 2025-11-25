Shader "UI/Tiling"
{
    Properties
    {
        [HideInInspector] _MainTex ("Texture", 2D) = "white" {}
        
        _DivisionX ("DivisionX", Float) = 1
        _DivisionY ("DivisionY", Float) = 1
        _PaddingRateX ("PaddingRateX", Range(0.0, 10.0)) = 0
        _PaddingRateY ("PaddingRateY", Range(0.0, 10.0)) = 0
        
        _SpeedX ("SpeedX", Float) = 0
        _SpeedY ("SpeedY", Float) = 0
        
        _Angle ("Angle", Range(-360.0, 360.0)) = 0
        _CenterX ("CenterX", Range(0.0, 1.0)) = 0.5
        _CenterY ("CenterY", Range(0.0, 1.0)) = 0.5
        
        [Toggle(UseCheckerPattern)] _UseCheckerPattern("Use Checker Pattern", Float) = 0
        
        // required for UI.Mask
        [HideInInspector]_StencilComp("Stencil Comparison", Float) = 8
        [HideInInspector]_Stencil("Stencil ID", Float) = 0
        [HideInInspector]_StencilOp("Stencil Operation", Float) = 0
        [HideInInspector]_StencilWriteMask("Stencil Write Mask", Float) = 255
        [HideInInspector]_StencilReadMask("Stencil Read Mask", Float) = 255
        [HideInInspector]_ColorMask("Color Mask", Float) = 15
        
        [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend ("SrcBlend", int) = 5
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlend ("DstBlend", int) = 10
        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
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
        Blend [_SrcBlend][_DstBlend]
        ColorMask [_ColorMask]
        
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            
            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

            sampler2D _MainTex;
            float4 _ClipRect;
            float4 _MainTex_ST;
            fixed _SpeedX;
            fixed _SpeedY;
            fixed _DivisionX;
            fixed _DivisionY;
            fixed _PaddingRateX;
            fixed _PaddingRateY;
            fixed _Angle;
            fixed _CenterX;
            fixed _CenterY;
            
            #pragma shader_feature UseCheckerPattern

            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                float4 worldPosition : TEXCOORD1;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            
            v2f vert (appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);

                o.worldPosition = v.vertex;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.color = v.color;

                v.uv.x -= _CenterX;
                v.uv.y -= _CenterY;
                
                v.uv.x = v.uv.x * _DivisionX;
                v.uv.y = v.uv.y * _DivisionY;

                float s;
                float c;
                sincos(_Angle / 180 * UNITY_PI, s, c);
                o.uv.x = v.uv.x * c - v.uv.y * s;
                o.uv.y = v.uv.x * s + v.uv.y * c;
                
                o.uv.x += _SpeedX * _Time.y;
                o.uv.y += _SpeedY * _Time.y;
                
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float checkerValue = 1;
                
                #ifdef UseCheckerPattern
                checkerValue = (float)((((int)i.uv.x + (int)i.uv.y) & 1) ^ 1);
                #endif
                
                i.uv.x = saturate(frac(i.uv.x) * (1.f + _PaddingRateX));
                i.uv.y = saturate(frac(i.uv.y) * (1.f + _PaddingRateY));
                
                fixed4 col = tex2D(_MainTex, i.uv) * i.color * checkerValue;

                #ifdef UNITY_UI_CLIP_RECT
                col.a *= UnityGet2DClipping(i.worldPosition.xy, _ClipRect);
                #endif

                #ifdef UNITY_UI_ALPHACLIP
                clip (col.a - 0.001);
                #endif
                
                return col;
            }
            ENDCG
        }
    }
    FallBack "Unlit/Texture"
}