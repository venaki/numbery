Shader "Custom/Big Win Coin"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        [Normal] _NormalTex ("Normal Texture", 2D) = "bump" {}
        _SpecularTex ("Specular Texture", 2D) = "white" {}
        
        _LightDirectionX ("Light Direction X", Range(-1, 1)) = 1
        _LightDirectionY ("Light Direction Y", Range(-1, 1)) = -1
        _LightDirectionZ ("Light Direction Z", Range(-1, 1)) = 1
        
        _Specular ("Specular", Float) = 1
        _SpecularPower ("SpecularPower", Float) = 1
        _SpecularColor ("Specular Color", Color) = (0, 0, 0, 1)
        [Enum(UnityEngine.Rendering.CompareFunction)] _ZTestMode ("ZTestMode", int) = 0
    }
    SubShader
    {
        Tags
        {
            "RenderType"="Opaque"
        }
        
        Cull Back
        ZWrite On
        ZTest [_ZTestMode]

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float4 tangent : TANGENT;
                float3 normal : NORMAL;
                float4 color : COLOR;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
                float3x3 tangentToWorld : TEXCOORD2;
            };

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.color = v.color;
                
                float3 worldNormal = normalize(UnityObjectToWorldNormal(v.normal));
                float3 worldTangent = normalize(UnityObjectToWorldDir(v.tangent));
                float3 worldBinormal = normalize(cross(worldNormal, worldTangent) * v.tangent.w * unity_WorldTransformParams.w);

                o.tangentToWorld = float3x3(worldTangent, worldBinormal, worldNormal);
                
                return o;
            }

            sampler2D _MainTex;
            sampler2D _NormalTex;
            sampler2D _SpecularTex;
            float _Specular;
            float _SpecularPower;
            float4 _SpecularColor;
            float _LightDirectionX;
            float _LightDirectionY;
            float _LightDirectionZ;

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 col = tex2D(_MainTex, i.uv);
                fixed3 normal = UnpackNormal(tex2D(_NormalTex, i.uv));
                fixed4 specular = tex2D(_SpecularTex, i.uv);
                normal = normalize(mul(normal, i.tangentToWorld));
                
                fixed3 lightDirection = fixed3(_LightDirectionX, _LightDirectionY, _LightDirectionZ);
                lightDirection = normalize(lightDirection);
                
                float NdotL = dot(-lightDirection, normal);

                fixed4 specularColor = saturate(pow(NdotL, _SpecularPower) * specular.x * _Specular * _SpecularColor);
                col.xyz = col.xyz * NdotL;
                col += specularColor;
                col.xyz += i.color.xyz;
                col.a *= i.color.a;
                
                return col;
            }
            ENDCG
        }
    }
}
