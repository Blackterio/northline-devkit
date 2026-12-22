// HEADER: Description = "Northline insignia";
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
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 Material m=Material::Init(i);
 float4 vinyl=g_tColor.Sample(g_sAniso,i.vTextureCoords.xy);
 clip(vinyl.a-.42);
 m.Roughness=.43;
 #if S_MODE_DEPTH
 return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
 #else
 m.Albedo=vinyl.rgb;
 m.Metalness=.08;
 return ShadingModelStandard::Shade(i,m);
 #endif
}
#endif
