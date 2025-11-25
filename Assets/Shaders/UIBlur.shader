Shader "UI/Blur"
{
    Properties
    {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint", Color) = (1,1,1,1)
        _BlurSize ("Blur Radius", Range(0, 5)) = 1.5

        // Stencil/Mask support (required for UI/Mask and RectMask2D)
        [HideInInspector] _StencilComp ("Stencil Comparison", Float) = 8
        [HideInInspector] _Stencil ("Stencil ID", Float) = 0
        [HideInInspector] _StencilOp ("Stencil Operation", Float) = 0
        [HideInInspector] _StencilWriteMask ("Stencil Write Mask", Float) = 255
        [HideInInspector] _StencilReadMask ("Stencil Read Mask", Float) = 255
        [HideInInspector] _ColorMask ("Color Mask", Float) = 15
        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
    }

    SubShader
    {
        Tags
        {
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
            "RenderType" = "Transparent"
            "PreviewType" = "Plane"
            "CanUseSpriteAtlas" = "True"
        }

        Stencil
        {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Cull Off
        Lighting Off
        ZTest [unity_GUIZTestMode]
        ZWrite Off
        Blend SrcAlpha OneMinusSrcAlpha
        ColorMask [_ColorMask]

        Pass
        {
            Name "UIBlur"

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // UI features
            #pragma multi_compile __ UNITY_UI_CLIP_RECT
            #pragma multi_compile __ UNITY_UI_ALPHACLIP

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            struct appdata_t
            {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float4 vertex        : SV_POSITION;
                fixed4 color         : COLOR;
                float2 texcoord      : TEXCOORD0;
                float4 worldPosition : TEXCOORD1;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _MainTex_TexelSize; // x = 1/width, y = 1/height
            fixed4 _Color;
            float4 _ClipRect;
            float _BlurSize;

            v2f vert(appdata_t v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.texcoord = TRANSFORM_TEX(v.texcoord, _MainTex);
                o.color = v.color * _Color;
                o.worldPosition = v.vertex;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                // Box blur (9-tap) around the current pixel
                float2 texel = _MainTex_TexelSize.xy * max(_BlurSize, 0.0);
                float2 uv = i.texcoord;

                fixed4 sum = fixed4(0,0,0,0);

                // center
                sum += tex2D(_MainTex, uv);

                // axial neighbors
                sum += tex2D(_MainTex, uv + float2( texel.x, 0));
                sum += tex2D(_MainTex, uv + float2(-texel.x, 0));
                sum += tex2D(_MainTex, uv + float2(0,  texel.y));
                sum += tex2D(_MainTex, uv + float2(0, -texel.y));

                // diagonal neighbors
                sum += tex2D(_MainTex, uv + float2( texel.x,  texel.y));
                sum += tex2D(_MainTex, uv + float2(-texel.x,  texel.y));
                sum += tex2D(_MainTex, uv + float2( texel.x, -texel.y));
                sum += tex2D(_MainTex, uv + float2(-texel.x, -texel.y));

                fixed4 col = sum / 9.0;

                // Apply vertex tint
                col *= i.color;

                // Respect RectMask2D clipping
                col.a *= UnityGet2DClipping(i.worldPosition.xy, _ClipRect);

                #ifdef UNITY_UI_ALPHACLIP
                clip(col.a - 0.001);
                #endif

                return col;
            }
            ENDCG
        }
    }

    FallBack "UI/Default"
}

