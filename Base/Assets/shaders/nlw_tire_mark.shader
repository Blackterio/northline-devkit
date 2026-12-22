// northline_tire_mark.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Rubber traces with a continuous soft brush edge";

#include "sbox/pass.slangh"

Mode( Forward );

#define CUSTOM_MATERIAL_INPUTS
#include "sbox/shared.slangh"

struct VertexInput
{
	float3 Position : POSITION < Semantic( None ); >;
	float4 Stroke : TEXCOORD0 < Semantic( None ); >;
	float4 Ground : TEXCOORD1 < Semantic( None ); >;
};

struct PixelInput
{
	float4 Stroke : TEXCOORD0;
	float4 Position : SV_Position;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
float4 NLWTraceFade < Attribute( "NLWTraceFade" ); Default4( 0, 0, 36, 2048 ); >;
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o;
	o.Position = Position3WsToPs( i.Position );
	o.Stroke = i.Stroke;
	float pointId = floor( i.Ground.z * 0.25 );
	float life = (NLWTraceFade.z - NLWTraceFade.x + i.Ground.w) / 8.0;
	float room = (NLWTraceFade.w - NLWTraceFade.y + pointId) / 192.0;
	o.Stroke.z *= smoothstep( 0.0, 1.0, min( life, room ) );
	return o;
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
BoolAttribute( translucent, true );
RenderState( DepthEnable, true );
RenderState( DepthWriteEnable, false );
RenderState( CullMode, NONE );
RenderState( BlendEnable, true );
RenderState( SrcBlend, ZERO );
RenderState( DstBlend, SRC_COLOR );

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float across = i.Stroke.x;
	float travelled = i.Stroke.y;
	float feather = 1.0 - smoothstep( 0.58, 1.0, abs( across ) + 0.045 * sin( travelled * 0.65 ) );
	float treads = 0.91 + 0.09 * sin( across * 24.0 + 0.14 * sin( travelled * 0.44 ) );
	float grain = 0.86 + 0.14 * frac( sin( dot( floor( float2( across * 18.0, travelled * 2.4 ) ), float2( 24.53, 53.91 ) ) ) * 43758.54 );
	float coverage = feather * treads * grain * saturate( i.Stroke.z );
	return float4( lerp( float3( 1.0, 1.0, 1.0 ), float3( 0.17, 0.15, 0.13 ), coverage ), 1.0 );
}

#endif // PS

