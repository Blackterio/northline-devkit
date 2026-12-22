// Opaque engine enamel, castings, turned metal and flexible fittings.
// The atlas alpha channel stores roughness, never coverage.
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
RenderState( CullMode, NONE );
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "Color", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float2 uv = i.vTextureCoords.xy;
	float4 surfaceData = g_tColor.SampleLevel( g_sBilinearClamp, uv, 0.0 );
	int finish = int( uv.x * 16.0 );
	Material m = Material::Init( i );
	m.Normal = normalize( i.vNormalWs ) * ( i.face ? 1.0 : -1.0 );
	m.Albedo = surfaceData.rgb;
	m.Roughness = clamp( surfaceData.a, 0.12, 0.88 );
	m.Metalness = (finish == 3 || finish == 6) ? 0.93 : (finish < 3 || finish >= 14) ? 0.62 : 0.04;
	m.AmbientOcclusion = 1.0 - 0.68 * smoothstep( 0.32, 0.94, frac( uv.x * 16.0 ) );
	return ShadingModelStandard::Shade( i, m );
}
#endif
