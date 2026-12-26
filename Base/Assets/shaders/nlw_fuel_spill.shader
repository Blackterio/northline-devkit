// Northline fuel film. The same quad follows the ground and the shrinking radius.
#include "sbox/pass.slangh"
Mode( Forward );
BoolAttribute( NeedsLightProbe, true );
#define CUSTOM_MATERIAL_INPUTS
#include "sbox/shared.slangh"

struct VertexInput
{
	float3 Position : POSITION < Semantic( None ); >;
	float4 Spill : TEXCOORD0 < Semantic( None ); >;
	float4 Ground : TEXCOORD1 < Semantic( None ); >;
};

struct PixelInput
{
	float4 Position : SV_Position;
	float4 Spill : TEXCOORD0;
	float4 Ground : TEXCOORD1;
	float3 WorldPosition : TEXCOORD2;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o;
	o.Position = Position3WsToPs( i.Position );
	o.Spill = i.Spill;
	o.Ground = i.Ground;
	o.WorldPosition = i.Position;
	return o;
}
#endif

#if ( PROGRAM == VFX_PROGRAM_PS )
#define DEPTH_STATE_ALREADY_SET
#define BLEND_MODE_ALREADY_SET
#define S_RENDER_BACKFACES 1
#include "sbox/pixel.slangh"
BoolAttribute( translucent, true );
RenderState( DepthEnable, true );
RenderState( DepthFunc, GREATER_EQUAL );
RenderState( DepthWriteEnable, false );
RenderState( BlendEnable, true );
RenderState( SrcBlend, SRC_ALPHA );
RenderState( DstBlend, INV_SRC_ALPHA );

float FilmNoise( float2 p )
{
	float2 t = frac( p );
	t = t * t * (3.0 - 2.0 * t);
	float base = dot( floor( p ), float2( 127.1, 311.7 ) );
	float4 corners = frac( sin( base + float4( 0.0, 127.1, 311.7, 438.8 ) ) * 43758.5453 );
	return lerp( lerp( corners.x, corners.y, t.x ), lerp( corners.z, corners.w, t.x ), t.y );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float3 up = normalize( i.Ground.xyz );
	float2 uv = i.Spill.xy;
	float2 seed = frac( i.Ground.w * float2( .037, .087 ) ) * 15.0;
	float pool = FilmNoise( uv * 3.2 + seed );
	float ripple = FilmNoise( uv * 7.6 - seed );
	float grain = FilmNoise( uv * 21.7 + seed );
	float edge = length( uv * float2( 1.09, 1.25 ) )
		+ .33 * (pool - .5) + .17 * (ripple - .5) + .068 * (grain - .5);
	float blur = clamp( fwidth( edge ), .016, .095 );
	float coverage = 1.0 - smoothstep( .91 - blur, .91 + blur, edge );
	coverage *= 1.0 - smoothstep( .91, .997, max( abs( uv.x ), abs( uv.y ) ) );
	// Trim the film where the ground falls away, e.g. over a curb.
	float gap = dot( up, i.WorldPosition - Depth::GetWorldPosition( i.Position.xy ) );
	coverage *= 1.0 - smoothstep( 1.35, 3.0, gap );
	clip( coverage - .002 );

	float3 view = CalculatePositionToCameraDirWs( i.WorldPosition );
	float facing = saturate( dot( view, up ) );
	float rim = smoothstep( .81, .91, edge );
	float thickness = .48 * pool + .21 * ripple + .31 * edge;
	float phase = thickness * 19.0 + facing * 7.4;
	float3 spectrum = .5 + .5 * cos( phase + float3( .0, 2.09, 4.19 ) );
	float sheen = smoothstep( .37, .88, thickness ) * (1.0 - .78 * i.Spill.w);
	float3 tangent = normalize( cross( float3( 0, 1, 0 ), up ) );
	float3 bitangent = cross( up, tangent );
	float3 waves = tangent * (ripple - .5) + bitangent * (pool - .5);
	Material film = Material::Init( i.WorldPosition - g_vHighPrecisionLightingOffsetWs.xyz, i.Position );
	film.Normal = normalize( up + waves * (.04 + .14 * rim) );
	film.GeometricNormal = up;
	film.WorldTangentU = tangent;
	film.WorldTangentV = bitangent;
	film.Albedo = float3( .009, .013, .018 ) + spectrum * (.11 * sheen);
	film.Roughness = .095 + .12 * grain + .22 * rim;
	film.Opacity = saturate( coverage * i.Spill.z * (.46 + .25 * (1.0 - facing) + .13 * pool) );
	// Broken reflections at the flame roots. The point light also illuminates the road.
	float flicker = .5 + .5 * sin( g_flTime * 16.0 + ripple * 8.0 + pool * 13.0 );
	film.Emission = float3( .65, .115, .009 ) * (i.Spill.w * flicker * smoothstep( .38, .92, ripple ) * (1.0 - rim));
	return ShadingModelStandard::Shade( film );
}
#endif
