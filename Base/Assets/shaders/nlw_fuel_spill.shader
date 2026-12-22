// northline_fuel_spill.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Wet fuel pooled on the ground";

#include "sbox/pass.slangh"

Mode( Forward );

#define CUSTOM_MATERIAL_INPUTS
#include "sbox/shared.slangh"

struct VertexInput
{
	float3 Position : POSITION < Semantic( None ); >;
	float4 Spill : TEXCOORD0 < Semantic( None ); >;
};

struct PixelInput
{
	float4 Spill : TEXCOORD0;
	float4 Position : SV_Position;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o;
	o.Position = Position3WsToPs( i.Position );
	o.Spill = i.Spill;
	return o;
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
BoolAttribute( translucent, true );
RenderState( DepthEnable, true );
RenderState( DepthWriteEnable, false );
RenderState( CullMode, NONE );
RenderState( BlendEnable, true );
RenderState( SrcBlend, SRC_ALPHA );
RenderState( DstBlend, INV_SRC_ALPHA );

float Noise2D( float2 p )
{
	float2 cell = floor( p );
	float2 t = frac( p );
	t = t * t * (3.0 - 2.0 * t);
	float base = dot( cell, float2( 127.1, 311.7 ) );
	float4 corners = frac( sin( base + float4( 0.0, 127.1, 311.7, 438.8 ) ) * 43758.5453 );
	return lerp( lerp( corners.x, corners.y, t.x ), lerp( corners.z, corners.w, t.x ), t.y );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float2 p = i.Spill.xy;
	float wobble = 0.26 * (Noise2D( p * 3.4 + 0.31 ) - 0.5) + 0.089 * (Noise2D( p * 7.8 ) - 0.5);
	float distance = length( (p + float2( 0.012, 0.027 )) * float2( 1.12, 1.28 ) ) + wobble;
	float edge = 1.0 - smoothstep( 0.91, 1.0, distance );
	float sheen = smoothstep( 0.35, 0.85, Noise2D( p * float2( 2.9, 5.2 ) + 4.7 ) );
	float3 film = lerp( float3( 0.055, 0.050, 0.046 ), float3( 0.19, 0.23, 0.23 ), sheen * 0.57 );
	film = lerp( film, float3( 0.085, 0.043, 0.027 ), i.Spill.w );
	return float4( film, edge * i.Spill.z * 0.71 );
}

#endif // PS

