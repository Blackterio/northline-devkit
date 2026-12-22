// Rear glass uses the catalog UVs, whose horizontal direction is already reversed.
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
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
    PixelInput o = ProcessVertex( i );
    return FinalizeVertex( o );
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "Color", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D NLWRearView < Attribute( "NLWRearView" ); SrgbRead( true ); >;
float NLWRearEnabled < Attribute( "NLWRearEnabled" ); Default( 0.0 ); >;
[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
    float2 uv=i.vTextureCoords.xy;
    if(NLWRearEnabled>0.5)
        return float4(NLWRearView.Sample(g_sAniso,uv).rgb,1.0);
    Material m=Material::Init(i);
    m.Albedo=g_tColor.Sample(g_sAniso,uv).rgb;
    m.Metalness=1;
    m.Roughness=0.036;
    return ShadingModelStandard::Shade(i,m);
}
#endif
