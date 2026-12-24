// Northline opaque engine surfaces. XY tangent normal, metalness and cavity
// share a linear BC7 sample. Roughness is in the albedo alpha channel.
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
CreateInputTexture2D( TextureSurface, Linear, 8, "", "_surface", "Surface", Default4( .5, .5, 0, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D NLWFinish < Channel( RGBA, Box( TextureSurface ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float NLWPatina < Default( 0.0 ); >;
[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
 float2 uv = i.vTextureCoords.xy;
 // Keep longitudinal detail on oblique faces. Limit both derivatives
 // together so a footprint stays inside the 16 texel padded region.
 float2 dx = ddx( uv ), dy = ddy( uv );
 float span = 2048.0 * sqrt( max( dot( dx, dx ), dot( dy, dy ) ) );
 float scale = 8.0 / max( 8.0, span );
 float4 color = g_tColor.SampleGrad( g_sAniso, uv, dx * scale, dy * scale );
 float4 finish = NLWFinish.SampleGrad( g_sAniso, uv, dx * scale, dy * scale );
 float2 xy = (finish.rg * 2.0 - 1.0) * (1.0 - smoothstep( 8.0, 32.0, span ));
 float3 normal = float3( xy, sqrt( saturate( 1.0 - dot( xy, xy ) ) ) );
 Material m = Material::Init( i );
 m.Normal = TransformNormal( normal, i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
 m.Albedo = color.rgb;
 m.Roughness = clamp( color.a, .14, .92 );
 m.Metalness = finish.b;
 m.AmbientOcclusion = finish.a;
 if ( NLWPatina > .5 )
 {
  float wear = saturate( .16 + .87 * ( 1 - finish.a ) + .42 * finish.b + color.a * .27 );
  m.Albedo = lerp( m.Albedo, float3( .18, .066, .025 ), wear );
  m.Metalness *= 1.0 - wear;
  m.Roughness = lerp( m.Roughness, .86, wear );
 }
 return ShadingModelStandard::Shade( i, m );
}
#endif
