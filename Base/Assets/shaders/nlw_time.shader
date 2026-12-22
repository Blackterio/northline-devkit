// Northline | metal channels, insulated leads and the three time registers.
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
BoolAttribute( NeedsLightProbe, true );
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
 PixelInput o=ProcessVertex(i);
 o.vTextureCoords.zw=i.vTexCoord2;
 return FinalizeVertex(o);
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
CreateInputTexture2D( TextureDetail, Linear, 8, "", "_detail", "", Default3(.5,.5,.5) );
Texture2D g_tDetail < Channel( RGB, Box( TextureDetail ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float NLWCharge < Attribute("NLWCharge"); Default(0); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 Material m=Material::Init(i);
 float2 uv=i.vTextureCoords.xy;
 float3 t=g_tColor.Sample(g_sAniso,uv).rgb;
 float zone=floor(uv.x*8)+floor(uv.y*4)*8;
 bool metal=zone<3 || zone==6 || zone==7;
 float3 detail=g_tDetail.Sample(g_sAniso,uv).rgb;
 float2 slope=(detail.rg-.5)*1.6;
 float3 normal=float3(slope,sqrt(saturate(1-dot(slope,slope))));
 m.Normal=TransformNormal(normal,i.vNormalWs,i.vTangentUWs,i.vTangentVWs);
 m.Roughness=clamp(detail.b,.18,.82);
 #if S_MODE_DEPTH
 return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
 #else
 float ao=1-.86*saturate(i.vTextureCoords.z);
 m.Metalness=metal?.69:.04;
 m.Albedo=t*ao;
 m.AmbientOcclusion=ao;
 if(zone==12 || zone==13)
 {
    m.Emission=t*float3(.19,.79,1.75)*(1.55+NLWCharge*9.5);
    m.Roughness=.19;
 }
 else if(zone>=16 && zone<24)
 {
    m.Emission=t*(.35+1.6*saturate(3*(max(t.r,t.g)-min(t.r,t.g))));
    m.Roughness=.3;
 }
 return ShadingModelStandard::Shade(i,m);
 #endif
}
#endif
