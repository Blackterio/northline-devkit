// Northline light sprites. The vertex shader turns every quad to the camera, shrinks it as the viewer leaves
// the lamp axis and fades it when something covers the lamp, so a lit vehicle needs no per-sprite work on the CPU.
#include "sbox/pass.slangh"
Mode( Forward );
#define CUSTOM_MATERIAL_INPUTS
#include "sbox/shared.slangh"

struct VertexInput
{
	float3 Center : POSITION < Semantic( None ); >;
	float3 Axis : NORMAL < Semantic( None ); >;
	float4 Shape : TEXCOORD0 < Semantic( None ); >;	// corner x, corner y, half width, channel
	float4 Light : TEXCOORD1 < Semantic( None ); >;	// linear color times intensity
	uint nInstanceTransformID : TEXCOORD13 < Semantic( InstanceTransformUv ); >;
};
struct PixelInput
{
	float4 Position : SV_Position;
	float2 Corner : TEXCOORD0;
	nointerpolation float3 Light : TEXCOORD1;
	float3 World : TEXCOORD2;
};
#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/instancing.slangh"
// One bit per channel: the NLWLightSprites kind, plus 9 or 18 for a left or right signal side. Switching a lamp changes this value and leaves the vertices alone.
int NLWLitKinds < Attribute( "NLWLitKinds" ); Default( 0 ); >;

// 1 with a clear line from the camera to the point, 0 with an obstacle well in front of it.
// The lens and the panels around the lamp are closer than the start of the fade.
float PointVisible( float3 p, float scale )
{
	float4 clip = Position3WsToPs( p );
	float2 ndc = clip.xy / max( clip.w, 0.0001 );
	if ( clip.w <= 0.0 || any( abs( ndc ) >= 1.0 ) ) return 1.0;
	float2 pixel = (ndc * float2( 0.5, -0.5 ) + 0.5) / g_vInvViewportSize;
	float gap = distance( p, g_vCameraPositionWs ) - distance( Depth::GetWorldPosition( pixel ), g_vCameraPositionWs );
	return 1.0 - smoothstep( 8.0, 12.0, gap / scale );
}

[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o = (PixelInput)0;
	o.Position = float4( 0, 0, 0, 1 );
	if ( ((NLWLitKinds >> int( i.Shape.w + 0.5 )) & 1) == 0 ) return o;
	float3x4 pose = GetTransformMatrix( i.nInstanceTransformID );
	float3 center = mul( pose, float4( i.Center, 1 ) );
	float3 axis = mul( (float3x3)pose, i.Axis );
	float scale = max( length( axis ), 0.0001 );
	float3 view = g_vCameraPositionWs - center;
	float d = max( length( view ), 0.01 );
	view /= d;
	// Full size on the lamp axis, gone 60 degrees away from it.
	float facing = saturate( 2.0 * dot( view, axis / scale ) - 1.0 );
	float radius = i.Shape.z * scale * facing;
	if ( radius <= 0.0 ) return o;
	float3 side = normalize( cross( view, abs( view.z ) > 0.99 ? float3( 0,1,0 ) : float3( 0,0,1 ) ) );
	float3 up = cross( side, view );
	// Five samples, so the glow fades out as an edge slides over the lamp.
	float3 h = side * (radius * 0.2);
	float3 v = up * (radius * 0.2);
	float seen = 0.2 * (PointVisible( center, scale ) + PointVisible( center + h, scale ) + PointVisible( center - h, scale )
		+ PointVisible( center + v, scale ) + PointVisible( center - v, scale ));
	if ( seen <= 0.0 ) return o;
	o.World = center + (side * i.Shape.x + up * i.Shape.y) * radius;
	o.Position = Position3WsToPs( o.World );
	// Depth only: clears the lens around the lamp without changing the size on screen.
	float4 near = Position3WsToPs( o.World + view * min( min( radius, 16.0 * scale ), d * 0.8 ) );
	o.Position.z = near.z / near.w * o.Position.w;
	o.Corner = i.Shape.xy;
	o.Light = i.Light.rgb * seen;
	return o;
}
#endif

#if ( PROGRAM == VFX_PROGRAM_PS )
BoolAttribute( translucent, true );
RenderState( DepthEnable, true );
RenderState( DepthFunc, GREATER_EQUAL );
RenderState( DepthWriteEnable, false );
RenderState( CullMode, NONE );
RenderState( BlendEnable, true );
RenderState( SrcBlend, ONE );
RenderState( DstBlend, ONE );
RenderState( SrcBlendAlpha, ZERO );
RenderState( DstBlendAlpha, ONE );

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float r2 = dot( i.Corner, i.Corner );
	clip( 1.0 - r2 );
	float glow = (exp2( -13.0 * r2 ) + 0.22 * exp2( -4.7 * r2 )) * (1.0 - smoothstep( 0.5, 1.0, r2 ));
	return float4( i.Light * (glow * Fog::Transmittance( i.World, i.Position.xy )), 0 );
}
#endif
