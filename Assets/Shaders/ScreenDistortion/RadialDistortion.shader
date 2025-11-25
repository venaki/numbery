Shader "Custom/Radial Distortion"
{
    Properties
    {
        [PerRendererData]_MainTex ("Main Texture", 2D) = "white" {}
        
        _DistortionTex ("Distortion Tex", 2D) = "white" {}
        
        _DistortionAmount ("Distortion Amount", Range(-1, 1)) = 0.1
        _DistortionCenter ("Distortion Center", Vector) = (0.5, 0.5, 0, 0)
        _DistortionRange ("Distortion Range", Float) = 0.25
        
        _Aspect ("Aspect", Float) = 2
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        
        Cull Back
        ZWrite Off
        
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata_t
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            sampler2D _DistortionTex;
            fixed _DistortionAmount;
            fixed2 _DistortionCenter;
            fixed _DistortionRange;
            fixed _Aspect;
            
            v2f vert (appdata_t v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv.xy = v.uv;

                fixed2 distortionUV = v.uv;
                distortionUV.y *= _Aspect;
                _DistortionRange = 1/ _DistortionRange;
                distortionUV = distortionUV * _DistortionRange - fixed2(_DistortionCenter.x * _DistortionRange - 0.5f, _DistortionCenter.y * _DistortionRange * _Aspect - 0.5f);
                o.uv.zw = distortionUV;

                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 distortionColor = tex2D(_DistortionTex, i.uv.zw);
                fixed distortion = distortionColor.a  * _DistortionAmount;

                fixed2 direction = normalize(i.uv - _DistortionCenter);

                fixed4 col = tex2D(_MainTex, i.uv - direction * distortion);
                
                return col;
            }
            ENDCG
        }
    }
    FallBack "Diffuse"
}