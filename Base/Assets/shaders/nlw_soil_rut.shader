// northline_soil_rut.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Lit wheel ruts with parallax depth, smeared mud and partial tread impressions";

#include "sbox/pass.slangh"

Mode( Forward );
BoolAttribute( NeedsLightProbe, true );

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
	float3 Ground : TEXCOORD1;
	float3 WorldPosition : TEXCOORD2;
	float4 Position : SV_Position;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
float4 NLWTraceFade < Attribute( "NLWTraceFade" ); Default4( 0, 0, 36, 2048 ); >;
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o;
	o.Position = Position3WsToPs( i.Position );
	o.WorldPosition = i.Position;
	o.Stroke = i.Stroke;
	float pointId = floor( i.Ground.z * 0.25 );
	float life = (NLWTraceFade.z - NLWTraceFade.x + i.Ground.w) / 8.0;
	float room = (NLWTraceFade.w - NLWTraceFade.y + pointId) / 192.0;
	o.Stroke.z *= smoothstep( 0.0, 1.0, min( life, room ) );
	o.Ground = float3( i.Ground.xy, i.Ground.z - pointId * 4.0 );
	return o;
}

#endif // VS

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

CreateInputTexture2D( SoilDetail, Linear, 8, "", "_soil", "Soil", Default3( 0.0, 0.5, 0.0 ) );
Texture2D SoilDetailMap < Channel( RGB, Box( SoilDetail ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;

float RutEdge( float2 p )
{
	return abs( p.x + sin( p.y * 0.39 ) * 0.041 + sin( p.y * 0.19 ) * 0.035 );
}

float RutHeight( float2 p )
{
	float edge = RutEdge( p );
	float bank = smoothstep( 0.36, 0.86, edge );
	float lip = 1.0 - smoothstep( 0.025, 0.19, abs( edge - 0.76 ) );
	return 0.23 + bank * 0.51 + lip * 0.29;
}

float MudNoise( float2 p, out float2 gradient )
{
	float2 cell = floor( p );
	float2 t = frac( p );
	float2 blend = t * t * (3.0 - 2.0 * t);
	float seed = dot( cell, float2( 127.1, 311.7 ) );
	float4 corners = frac( sin( seed + float4( 0.0, 127.1, 311.7, 438.8 ) ) * 43758.54 );
	float lower = lerp( corners.x, corners.y, blend.x );
	float upper = lerp( corners.z, corners.w, blend.x );
	gradient = float2( lerp( corners.y - corners.x, corners.w - corners.z, blend.y ), upper - lower )
		* (6.0 * t * (1.0 - t));
	return lerp( lower, upper, blend.y );
}

float MudNoise( float2 p )
{
	float2 gradient;
	return MudNoise( p, gradient );
}

float TreadBlock( float across, float row, float2 size, float2 feather )
{
	float2 distance = abs( float2( across, frac( row + 0.5 ) - 0.5 ) );
	float2 shape = 1.0 - smoothstep( size - feather, size + feather, distance );
	return shape.x * shape.y;
}

float TreadImprint( float2 p, float pitch, float2 feather )
{
	float x = abs( p.x );
	float row = p.y / pitch;
	float stagger = smoothstep( -0.15, 0.15, p.x ) * 0.24;
	float center = TreadBlock( p.x, row + x * 1.25, float2( 0.15, 0.27 ), feather );
	float rib = TreadBlock( x - 0.32, row - x * 1.2 + stagger, float2( 0.125, 0.31 ), feather );
	float shoulder = TreadBlock( x - 0.58, row + x * 0.7 + stagger, float2( 0.10, 0.25 ), feather );
	return max( center * 0.78, max( rib, shoulder * 0.80 ) );
}

float2 ParallaxRut( float2 uv, float2 shift, int steps )
{
	float layer = 0.0;
	float2 p = uv;
	float delta = rcp( (float)steps );
	float before = 1.0 - RutHeight( p );
	for ( int i = 0; i < steps; i++ )
	{
		float2 next = p - shift * delta;
		layer += delta;
		float after = 1.0 - RutHeight( next ) - layer;
		if ( after <= 0.0 )
			return lerp( p, next, saturate( before / max( before - after, 0.0001 ) ) );
		p = next;
		before = after;
	}
	return p;
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float2 uv = i.Stroke.xy;
	float opacity = saturate( i.Stroke.z );
	float halfWidth = max( i.Ground.x, 1.0 );
	float wet = saturate( i.Ground.y );
	float3 toEye = CalculatePositionToCameraDirWs( i.WorldPosition );
	float3 dx = ddx( i.WorldPosition );
	float3 dy = ddy( i.WorldPosition );
	float2 soilDx = dx.xy;
	float2 soilDy = dy.xy;
	float2 dxUv = ddx( uv );
	float2 dyUv = ddy( uv );
	float det = dxUv.x * dyUv.y - dxUv.y * dyUv.x;
	float3 up = normalize( cross( dx, dy ) );
	if ( dot( up, toEye ) < 0.0 ) up = -up;
	float3 across = normalize( (dx * dyUv.y - dy * dxUv.y) * sign( det ) );
	float3 forward = normalize( (dy * dxUv.x - dx * dyUv.x) * sign( det ) );
	float distance = length( i.WorldPosition - g_vCameraPositionWs );
	float pitch = max( 2.8, halfWidth * 0.72 );
	float2 treadFootprint = abs( dxUv ) + abs( dyUv );
	treadFootprint.y = treadFootprint.y / pitch + treadFootprint.x * 1.25;
	float2 treadFeather = clamp( treadFootprint, float2( 0.026, 0.055 ), float2( 0.14, 0.24 ) );
	float treadStrength = (1.0 - smoothstep( 0.08, 0.27, max( treadFootprint.x, treadFootprint.y ) ))
		* lerp( 0.47, 1.0, wet );
	clip( opacity - 0.003 );

	float relief = min( i.Stroke.w, halfWidth * 0.82 ) * (1.0 - smoothstep( 900.0, 2250.0, distance ));
	float2 shift = float2( dot( toEye, across ) / halfWidth, dot( toEye, forward ) )
		* relief / max( 0.28, dot( toEye, up ) );
	shift = clamp( shift, float2( -0.51, -10.0 ), float2( 0.51, 10.0 ) );
	float2 p = uv;
	[branch] if ( relief > 0.022 )
		p = ParallaxRut( uv, shift, distance < 800.0 ? 9 : 5 );

	float2 sampleWorld = i.WorldPosition.xy + across.xy * ((p.x - uv.x) * halfWidth) + forward.xy * (p.y - uv.y);
	float3 soil = SoilDetailMap.SampleGrad( g_sAniso, sampleWorld * 0.047, soilDx * 0.047, soilDy * 0.047 ).rgb;
	float2 grainUv = sampleWorld * 0.32 + float2( 0.37, 0.71 );
	float2 grainDx = soilDx * 0.32;
	float2 grainDy = soilDy * 0.32;
	float3 grain = SoilDetailMap.SampleGrad( g_sAniso, grainUv, grainDx, grainDy ).rgb;

	// Elongate the smears along the path and vary their position from one wheel to the next.
	float footprint = max( length( soilDx ), length( soilDy ) );
	float patch = lerp( MudNoise( sampleWorld * 0.17 ), 0.5, smoothstep( 1.8, 5.0, footprint ) );
	float2 streakUv = p * float2( halfWidth * 0.46, 0.10 ) + sampleWorld.yx * 0.025;
	float streak = lerp( MudNoise( streakUv ), 0.5, smoothstep( 0.65, 2.4, footprint ) );
	float smear = smoothstep( 0.28, 0.73, patch * 0.57 + streak * 0.43 );
	float rim = 1.0 - smoothstep( 0.045, 0.23, abs( RutEdge( p ) - 0.75 ) );
	float2 clodGradient;
	float detailFade = 1.0 - smoothstep( 0.28, 1.15, footprint );
	float crumb = MudNoise( sampleWorld * 0.83, clodGradient );
	float crumbBand = smoothstep( 0.53, 0.84, crumb );
	float clods = saturate( smoothstep( 0.15, 0.51, soil.r * 0.70 + grain.r * 0.30 )
		+ crumbBand * detailFade * (0.25 + 0.45 * rim) ) * lerp( 0.72, 1.0, rim );
	float wetFilm = wet * smear * (1.0 - rim * 0.8) * (1.0 - clods);
	float ragged = (patch - 0.5) * 0.25 + (soil.r - 0.16) * 0.26 + (crumb - 0.5) * 0.15 * detailFade;
	float width = max( abs( uv.x ), RutEdge( p ) + ragged );
	float coverage = opacity * (1.0 - smoothstep( 0.76, 1.0, width ));
	coverage *= lerp( 0.85, 1.0, saturate( (1.0 - width) * 3.2 + clods ) );

	float imprintStrength = treadStrength * lerp( 1.0, 0.06, smear ) * (1.0 - clods * 0.68);
	float2 treadUv = p + float2( (soil.g - 0.52) * 0.31 + (patch - 0.5) * 0.12,
		((streak - 0.5) * 0.33 + (grain.g - 0.52) * 0.21) * pitch );
	treadFeather += smear * float2( 0.045, 0.085 );
	float treadDepth = lerp( 0.070, 0.22, wet ) * imprintStrength;
	float2 stepX = float2( 0.038, 0.0 );
	float2 stepY = float2( 0.0, pitch * 0.052 );
	float riseX = (RutHeight( p + stepX ) - RutHeight( p - stepX )) * relief;
	float riseY = (RutHeight( p + stepY ) - RutHeight( p - stepY )) * relief;
	riseX -= (TreadImprint( treadUv + stepX, pitch, treadFeather ) - TreadImprint( treadUv - stepX, pitch, treadFeather )) * treadDepth;
	riseY -= (TreadImprint( treadUv + stepY, pitch, treadFeather ) - TreadImprint( treadUv - stepY, pitch, treadFeather )) * treadDepth;
	float2 grainX = SoilDetailMap.SampleGrad( g_sAniso, grainUv + across.xy * 0.055, grainDx, grainDy ).rg;
	float2 grainY = SoilDetailMap.SampleGrad( g_sAniso, grainUv + forward.xy * 0.055, grainDx, grainDy ).rg;
	float2 grainStrength = float2( 0.92, 0.36 ) * (1.0 + clods * 0.9 + rim * 0.65) * (1.0 - wetFilm * 0.53);
	float slopeX = riseX / (2.0 * stepX.x * halfWidth) + dot( grainX - grain.rg, grainStrength );
	float slopeY = riseY / (2.0 * stepY.y) + dot( grainY - grain.rg, grainStrength );
	// Give loose clods their own relief so their edges respond to direct light.
	float clodSlope = 4.0 * crumbBand * (1.0 - crumbBand) * (0.34 + 0.38 * rim)
		* (1.0 - wetFilm * 0.57) * detailFade;
	slopeX += dot( clodGradient, across.xy ) * clodSlope;
	slopeY += dot( clodGradient, forward.xy ) * clodSlope;

	float pressed = TreadImprint( treadUv, pitch, treadFeather ) * imprintStrength;
	float tone = saturate( 0.08 + soil.g * 0.45 + grain.g * 0.28 + rim * 0.12 + clods * 0.21
		+ (patch - 0.5) * 0.36 + (streak - 0.5) * 0.22 - pressed * 0.17 - wetFilm * 0.18 );
	float3 drySoil = lerp( float3( 0.048, 0.023, 0.010 ), float3( 0.30, 0.184, 0.085 ), tone );
	if ( i.Ground.z > 1.5 ) drySoil *= float3( 1.23, 1.39, 1.60 );
	else if ( i.Ground.z > 0.5 ) drySoil *= float3( 0.87, 1.08, 1.40 );

	Material soilMaterial = Material::Init( i.WorldPosition - g_vHighPrecisionLightingOffsetWs.xyz, i.Position );
	soilMaterial.Albedo = drySoil * lerp( 1.0, 0.57, wet );
	soilMaterial.Normal = normalize( up - across * slopeX - forward * slopeY );
	soilMaterial.GeometricNormal = up;
	soilMaterial.WorldTangentU = across;
	soilMaterial.WorldTangentV = forward;
	soilMaterial.Roughness = clamp( 0.88 - wet * 0.13 - wetFilm * 0.37 + clods * 0.19 + grain.b * 0.10, 0.36, 0.98 );
	soilMaterial.AmbientOcclusion = 1.0 - pressed * 0.16 - clods * 0.16;
	soilMaterial.Opacity = saturate( coverage * (0.94 + clods * 0.17 + wetFilm * 0.12) );
	return ShadingModelStandard::Shade( soilMaterial );
}

#endif // PS

