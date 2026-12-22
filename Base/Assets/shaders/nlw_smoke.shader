// Northline smoke. A quad bounds a sphere, the pixel shader integrates its
// density up to scene depth. No fullscreen pass or volume textures.
#include "sbox/pass.slangh"
Mode( Forward );
#define CUSTOM_MATERIAL_INPUTS
#include "sbox/shared.slangh"

struct VertexInput
{
	float3 Center : POSITION < Semantic( None ); >;
	float4 Data : TEXCOORD0 < Semantic( None ); >;
	float4 Field : TEXCOORD1 < Semantic( None ); >;
};
struct PixelInput
{
	float4 Position : SV_Position;
	float3 Ray : TEXCOORD0;
	float3 Center : TEXCOORD1;
	float3 Data : TEXCOORD2;
	float4 Field : TEXCOORD3;
};
#if ( PROGRAM == VFX_PROGRAM_VS )
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o;
	float3 center = i.Center - g_vCameraPositionWs;
	float r = abs( i.Data.x );
	float d = max( length( center ), 0.01 );
	float3 view = center / d;
	float3 side = normalize( cross( view, abs( view.z ) > 0.99 ? float3( 0,1,0 ) : float3( 0,0,1 ) ) );
	float3 up = cross( side, view );
	float fade = smoothstep( 1.03, 1.95, d / r );
	float extent = r * rsqrt( max( 0.22, 1.0 - r*r/(d*d) ) );
	o.Ray = center + (side * sign( i.Data.x ) + up * i.Data.y) * extent;
	o.Position = Position3WsToPs( g_vCameraPositionWs + o.Ray * max( 0.02, 1.0 - r/d ) );
	o.Center = center;
	o.Data = float3( r, i.Data.z * fade, i.Data.w );
	o.Field = i.Field;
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
RenderState( SrcBlendAlpha, ONE );
RenderState( DstBlendAlpha, INV_SRC_ALPHA );
RenderState( DstBlend, INV_SRC_ALPHA );

// Integer keys keep shared corners identical across neighbouring cells,
// including negative noise coordinates and shader compilers using FMA.
float4 HashSmoke( uint4 key )
{
	key ^= key >> 16;
	key *= 0x7feb352du;
	key ^= key >> 15;
	key *= 0x846ca68bu;
	key ^= key >> 16;
	return float4( key & 0x00ffffffu ) * (1.0 / 16777216.0);
}
float SmokeNoise( float3 p )
{
	float3 b = floor( p );
	float3 f = frac( p );
	f = f*f*(3.0 - 2.0*f);
	uint4 h = asuint( int( dot( b, float3( 1, 37, 113 ) ) ) ) + uint4( 0, 1, 37, 38 );
	float4 z = lerp( HashSmoke( h ), HashSmoke( h + 113u ), f.z );
	float2 y = lerp( z.xy, z.zw, f.y );
	return lerp( y.x, y.y, f.x );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float3 ray = normalize( i.Ray );
	float invR = rcp( i.Data.x );
	float t = dot( ray, i.Center );
	float3 offset = (ray*t - i.Center) * invR;
	float h2 = 1.0 - dot( offset, offset );
	clip( h2 );
	float h = sqrt( max( 0, h2 ) );
	float3 hit = Depth::GetWorldPosition( i.Position.xy ) - g_vCameraPositionWs;
	float end = clamp( (dot( hit, ray ) - t)*invR, -h, h );
	clip( end + h - 0.001 );
	// Exact integral of (1 - radius^2) over the visible chord, then
	// modulate with two octaves of advected, world-oriented turbulence.
	float column = (end+h) * (2.0*h2 + end*h - end*end) * 0.25;
	float3 p = offset + ray * ((end - h) * 0.5);
	float3 coord = p * i.Field.w + i.Field.xyz;
	// Shear the fine eddies through the broad rising layer without another sample.
	float3 fine = coord * 2.36 + 2.1 + float3( 0.41, -0.24, -1.0 ) * i.Data.z;
	float field = SmokeNoise( coord ) * 0.68 + SmokeNoise( fine ) * 0.32;
	float density = column * smoothstep( 0.225, 0.78, field + column * 0.06 );
	float light = saturate( 0.52 + p.z * 0.34 + (field - 0.5) * 0.64 );
	float3 tint = i.Data.y < 0 ? lerp( float3(0.055,0.06,0.067), float3(0.255,0.265,0.28), light )
		: lerp( float3(0.22,0.24,0.27), float3(0.81,0.84,0.88), light );
	float alpha = 1.0 - exp2( -abs( i.Data.y ) * density );
	return float4( tint * alpha, alpha );
}
#endif
