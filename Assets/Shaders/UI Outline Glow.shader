Shader "UI/UI Outline Glow"
{
    Properties
    {
        _MainTex ("Sprite Texture", 2D) = "white" {}
        _LineColor ("Line Color", Color) = (1,1,1,1)
        _Thickness ("Thickness", Range(0.0, 10)) = 1
        _Softness("Softness", Range(0.0, 10)) = 0.05
        
        [HideInInspector] _AtlasInSpriteVector ("Atlas In Sprite Vector", Vector) = (0, 0, 0, 0)

        [HideInInspector]_StencilComp("Stencil Comparison", Float) = 8
        [HideInInspector]_Stencil("Stencil ID", Float) = 0
        [HideInInspector]_StencilOp("Stencil Operation", Float) = 0
        [HideInInspector]_StencilWriteMask("Stencil Write Mask", Float) = 255
        [HideInInspector]_StencilReadMask("Stencil Read Mask", Float) = 255

        [HideInInspector]_ColorMask("Color Mask", Float) = 15

        [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend ("SrcBlend", int) = 5
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlend ("DstBlend", int) = 10
        [Enum(UnityEngine.Rendering.CullMode)] _CullMode ("CullMode", int) = 0
        [Enum(UnityEngine.Rendering.CompareFunction)] _ZTestMode ("ZTestMode", int) = 0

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

        Stencil
        {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Lighting Off
        Cull [_CullMode]
        Blend [_SrcBlend][_DstBlend]
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        ColorMask [_ColorMask]

        Pass
        {
            Name "Default"
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

            struct appdata_t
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
                UNITY_VERTEX_OUTPUT_STEREO
            };

            sampler2D _MainTex;
            float4 _LineColor;
            float4 _ClipRect;
            float4 _MainTex_ST;
            float4 _MainTex_TexelSize;
            float4 _AtlasInSpriteVector;
            float _Thickness;
            float _Softness;

            v2f vert(appdata_t v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);

                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.color = v.color;
                return o;
            }

            fixed4 SampleSpriteTexture(float2 uv)
            {
                float2 offsets;
                offsets = float2(_Thickness * 2, _Thickness * 2);

                float2 bigsize = float2(_MainTex_TexelSize.z, _MainTex_TexelSize.w);
                float2 smallsize = float2(_MainTex_TexelSize.z - offsets.x, _MainTex_TexelSize.w - offsets.y);

                float2 uv_changed = float2
                (
                    uv.x * bigsize.x / smallsize.x - 0.5 * offsets.x / smallsize.x,
                    uv.y * bigsize.y / smallsize.y - 0.5 * offsets.y / smallsize.y
                );

                if (uv_changed.x < 0 || uv_changed.x > 1 || uv_changed.y < 0 || uv_changed.y > 1)
                {
                    return float4(0, 0, 0, 0);
                }

                fixed4 color = tex2D(_MainTex, uv_changed);

                #if UNITY_TEXTURE_ALPHASPLIT_ALLOWED
				if (_AlphaSplitEnabled)
					color.a = tex2D (_AlphaTex, uv).r;
                #endif //UNITY_TEXTURE_ALPHASPLIT_ALLOWED

                return color;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float thicknessX = _Thickness / _MainTex_TexelSize.z;
                float thicknessY = _Thickness / _MainTex_TexelSize.w;

                i.uv = clamp(i.uv, _AtlasInSpriteVector.xy, _AtlasInSpriteVector.zw);

                fixed alpha = SampleSpriteTexture(i.uv + fixed2(0, +thicknessY)).a +
                    SampleSpriteTexture(i.uv + fixed2(0, -thicknessY)).a +
                    SampleSpriteTexture(i.uv + fixed2(+thicknessX, 0)).a +
                    SampleSpriteTexture(i.uv + fixed2(-thicknessX, 0)).a +
                    SampleSpriteTexture(i.uv + fixed2(+thicknessX * cos(3.14 / 4), -thicknessY * sin(3.14 / 4))).a +
                    SampleSpriteTexture(i.uv + fixed2(-thicknessX * cos(3.14 / 4), +thicknessY * sin(3.14 / 4))).a +
                    SampleSpriteTexture(i.uv + fixed2(-thicknessX * cos(3.14 / 4), -thicknessY * sin(3.14 / 4))).a +
                    SampleSpriteTexture(i.uv + fixed2(+thicknessX * cos(3.14 / 4), +thicknessY * sin(3.14 / 4))).a;

                alpha /= 8;
                alpha = (alpha - smoothstep(0.8, 1, alpha)) * _Softness;
                
                fixed4 color = SampleSpriteTexture(i.uv) * i.color;
                color += _LineColor * alpha;

                #ifdef UNITY_UI_ALPHACLIP
                clip (color.a - 0.001);
                #endif

                return color;
            }
            ENDCG
        }
    }
}