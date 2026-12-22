// Preserve the authored alpha channel separately from opacity. Trim stores a
// chrome mask here, while meshes and printed decals use it as coverage.
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
BoolAttribute( NeedsLightProbe, true );
#include "sbox/common_features.slangh"
#include "sbox/shared.slangh"

#include "nlw_outlet.slangh"

struct VertexInput
{
	#include "sbox/common_vertex_input.slangh"
};
struct PixelInput
{
	#include "sbox/common_pixel_input.slangh"
	float4 NorthlineCut : TEXCOORD11;
	float3 WheelRest : TEXCOORD8;
	float LampPosition : TEXCOORD9;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"
#include "nlw_flex.slangh"
// Coordinates from the first (chassis) transform of the same instance the
// engine just drew. Vertices of a swinging panel use their own bone in
// ProcessVertex, but the dirt/sticker projection uses the assembled frame.
// The columns include scale. Both outputs are independent of world position.
float3 NorthlineLocalPosition( VertexInput i, float3 world, out float3 metric )
{
	float3x4 frame = GetTransformMatrix( i.nInstanceTransformID );
	float3 d = world - mul( frame, float4( 0, 0, 0, 1 ) );
	float3 x = mul( frame, float4( 1, 0, 0, 0 ) );
	float3 y = mul( frame, float4( 0, 1, 0, 0 ) );
	float3 z = mul( frame, float4( 0, 0, 1, 0 ) );
	float3 projected = float3( dot( d, x ), dot( d, y ), dot( d, z ) );
	float3 inv = rsqrt( max( float3( dot( x, x ), dot( y, y ), dot( z, z ) ), 1e-12 ) );
	metric = projected * inv;
	return metric * inv;
}


[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	float3 wheelRest = i.vPositionOs;
	i.vPositionOs = NorthlineFlex( wheelRest );
	PixelInput o = ProcessVertex( i );
	o.WheelRest = wheelRest;
	float3 metric;
	o.LampPosition = NorthlineLocalPosition( i, o.vPositionWs, metric ).y;
	o.NorthlineCut = NorthlineOpening( o.vPositionWs );
	return FinalizeVertex( o );
}
#endif

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "nlw_detail.slangh"
#include "nlw_wheel.slangh"

CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "Color", Default3( 1, 1, 1 ) );
CreateInputTexture2D( TextureNormal, Linear, 8, "NormalizeNormals", "_normal", "Normal", Default3( 0.5, 0.5, 1 ) );
CreateInputTexture2D( TextureRoughness, Linear, 8, "Inverse", "_rough", "Roughness", Default3( 0.5, 0.5, 0.5 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D g_tNormal < Channel( RGBA, HemiOctIsoRoughness_RG_B( TextureNormal, TextureRoughness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float TrimMask < Default( 0 ); >;
float Cutout < Default( 0 ); >;
float LampAtlas < Default( 0 ); >;
float4 NLWBeam < Attribute( "NLWBeam" ); Default4( 1, 0.94, 0.84, 0 ); >;
float4 NLWStop < Attribute( "NLWStop" ); Default4( 1, 0.045, 0.025, 0 ); >;

void NorthlineLamp( inout Material m, PixelInput i )
{
	float forward = i.LampPosition;
	float3 c = m.Albedo;
	float lightness = max( c.r, max( c.g, c.b ) );
	float neutral = 1.0 - smoothstep( 0.10, 0.42, (lightness-min(c.r,min(c.g,c.b)))/max(0.03,lightness) );
	float red = smoothstep( 0.09, 0.52, c.r - max( c.g * 2.8, c.b * 1.8 ) );
	float front = smoothstep( 12.0, 36.0, forward ) * neutral;
	float rear = smoothstep( 12.0, 36.0, -forward ) * red;
	m.Emission = (NLWBeam.rgb * NLWBeam.w * front + NLWStop.rgb * NLWStop.w * rear) * sqrt( lightness );
	m.Roughness = 0.27;
}

float WheelAtlas < Default( 0 ); >;

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	NorthlineClipOutlet( i.NorthlineCut );
	float2 uv = i.vTextureCoords.xy;
	float4 texel = NorthlineSample( g_tColor, uv );
	if ( Cutout > 0.5 ) clip( texel.a - 0.45 );
	Material m = Material::Init( i );
	m.Normal = normalize( i.vNormalWs );
	[branch] if ( NorthlineDetail < 1.5 )
		m.Normal = TransformNormal( DecodeHemiOctahedronNormal( NorthlineSample( g_tNormal, uv ).rg ),
			i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
	float polish = TrimMask * smoothstep( 0.70, 0.92, texel.a );
	m.Albedo = texel.rgb;
	m.Metalness = lerp( 0.07, 0.90, polish );
	m.Roughness = lerp( 0.58, 0.19, polish );
	if ( LampAtlas > 0.5 ) NorthlineLamp( m, i );
	if ( WheelAtlas > 0.5 )
		{
		NorthlineWheelFinish( m, uv, 0.76, WheelAtlas < 1.5 );
		NorthlineCustomizeWheel( m, uv, i.WheelRest, i.vNormalWs, i.vPositionWs, WheelAtlas < 1.5 );
	}
	return ShadingModelStandard::Shade( i, m );
}
#endif
