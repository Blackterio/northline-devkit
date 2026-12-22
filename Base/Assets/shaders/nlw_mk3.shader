// HEADER: Description = "Northline Aggressor Mk III";
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
#include "sbox/common_features.slangh"
#include "sbox/shared.slangh"
struct VertexInput
{
 #include "sbox/common_vertex_input.slangh"
};
struct PixelInput
{
 #include "sbox/common_pixel_input.slangh"
};
#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"
[shader("vertex")] PixelInput MainVs(VertexInput i)
{
 return FinalizeVertex(ProcessVertex(i));
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "sbox/classes/light.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
CreateInputTexture2D( TextureNormal, Linear, 8, "NormalizeNormals", "_normal", "", Default3( .5, .5, 1 ) );
CreateInputTexture2D( TextureRoughness, Linear, 8, "", "_rough", "", Default3( .5, .5, .5 ) );
CreateInputTexture2D( TextureMetalness, Linear, 8, "", "_metal", "", Default3( .5, .5, .5 ) );
CreateInputTexture2D( TextureEmission, Linear, 8, "", "_emission", "", Default3( 0, 0, 0 ) );
Texture2D g_tColor < Channel( RGB, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D g_tNormal < Channel( RGB, Box( TextureNormal ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D g_tRough < Channel( RGB, Box( TextureRoughness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D g_tMetal < Channel( RGB, Box( TextureMetalness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D g_tTrim < Channel( RGB, Box( TextureEmission ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float NLWPower < Attribute("NLWPower"); Default(0); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 Material m=Material::Init(i);
 float2 uv=i.vTextureCoords.xy;
 m.Roughness=g_tRough.Sample(g_sAniso,uv).r;
 m.Normal=TransformNormal(DecodeNormal(g_tNormal.Sample(g_sAniso,uv).rgb),i.vNormalWs,i.vTangentUWs,i.vTangentVWs);
 #if S_MODE_DEPTH
 return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
 #else
 float tile=floor(uv.x);
 float2 led=(float2(fmod(tile,4.0),floor(tile*.25))+frac(uv*4.0))*.25;
 float mask=g_tTrim.SampleGrad(g_sAniso,led,ddx(uv),ddy(uv)).r*step(.5,tile);
 m.Albedo=lerp(g_tColor.Sample(g_sAniso,uv).rgb,float3(.065,.003,.004),mask);
 m.Metalness=g_tMetal.Sample(g_sAniso,uv).r;
 m.Emission=float3(1,.004,.008)*mask*NLWPower;
 return ShadingModelStandard::Shade(i,m);
 #endif
}
#endif
