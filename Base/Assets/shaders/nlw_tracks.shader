// HEADER: Description = "Northline tracked suspension";
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
#include "sbox/common_features.slangh"
#include "sbox/shared.slangh"
float4 BogieL < Attribute("BogieL"); Default4(0,0,0,0); >;
float4 BogieR < Attribute("BogieR"); Default4(0,0,0,0); >;
float4 Belt < Attribute("Belt"); Default4(0,0,0,0); >;
float3 BeltUp < Attribute("BeltUp"); Default3(0,0,1); >;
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
 float3 p=i.vPositionOs;
 bool left=p.y>0;
 float4 b=left?BogieL:BogieR;
 float tail=left?Belt.x:Belt.y;
 float x=clamp((p.x+76.9)/41.025,0.0,4.0);
 float d=x<1?lerp(b.x,b.y,x):x<2?lerp(b.y,b.z,x-1):x<3?lerp(b.z,b.w,x-2):lerp(b.w,tail,x-3);
 float blend=(1.0-smoothstep(-31.0,-11.0,p.z))*(1.0-smoothstep(83.0,124.0,abs(p.x-5.0)));
 o.vPositionWs+=BeltUp*(blend*d);
 o.vPositionPs=Position3WsToPs(o.vPositionWs);
 o.vTextureCoords.x+=left?Belt.z:Belt.w;
 return FinalizeVertex(o);
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "sbox/classes/light.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGB, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 Material m=Material::Init(i);
 m.Roughness=.63;
 #if S_MODE_DEPTH
 return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
 #else
 m.Albedo=g_tColor.Sample(g_sAniso,i.vTextureCoords.xy).rgb;
 m.Metalness=.42;
 return ShadingModelStandard::Shade(i,m);
 #endif
}
#endif
