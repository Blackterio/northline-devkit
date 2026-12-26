// northline_paint_chip.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Layered vehicle paint with local procedural metal wrinkles and exposed steel";

#include "sbox/pass.slangh"

Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
BoolAttribute( NeedsLightProbe, true );
#include "sbox/common_features.slangh"

#include "sbox/shared.slangh"
float TrimHideGeometry < Default( 0.0 ); >;

#include "nlw_outlet.slangh"

struct VertexInput
{
	#include "sbox/common_vertex_input.slangh"
};

struct PixelInput
{
	#include "sbox/common_pixel_input.slangh"
	float4 NorthlineCut : TEXCOORD11;
	float3 RestPosition : TEXCOORD8;
	float3 BodyPosition : TEXCOORD9;
	float3 FrameMetric : TEXCOORD10;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"
#include "nlw_flex.slangh"
#include "nlw_panels.slangh"

[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	// Badge and isolated-trim materials skip skinning and rasterization.
	[branch] if ( TrimHideGeometry > 0.5 )
	{
		PixelInput hidden = (PixelInput)0;
		hidden.vPositionPs = float4( 0.0, 0.0, 2.0, 1.0 );
		return hidden;
	}
	float3 wheelRest = i.vPositionOs;
	i.vPositionOs = NorthlineFlex( wheelRest );
	PixelInput o = ProcessVertex( i );
	o.NorthlineCut = NorthlineOpening( o.vPositionWs );
	o.RestPosition = wheelRest;
	NorthlineLocalPosition( i, o.vPositionWs, o.FrameMetric );
	o.BodyPosition = BodyBindPosition( i );
	return FinalizeVertex( o );
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "nlw_detail.slangh"
#include "sbox/classes/env_map.slangh"

CreateInputTexture2D( FactoryFinish, Linear, 8, "", "_finish", "Paint", Default3( 0.5, 0.0, 0.0 ) );
Texture2D FactoryFinishMap < Channel( RGB, Box( FactoryFinish ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
CreateInputTexture2D( RoadMud, Linear, 8, "", "_mud", "Mud", Default3( 0.0, 0.5, 0.0 ) );
Texture2D RoadMudMap < Channel( RGB, Box( RoadMud ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float GrimeColorIndex < Default( 0.0 ); >;
float GrimeNormalIndex < Default( 0.0 ); >;
float GrimeRmaIndex < Default( 0.0 ); >;
#include "nlw_wheel.slangh"
float NorthlineSurface < Attribute( "NorthlineSurface" ); Default( 1.0 ); >;
float NorthlineWheelAtlas < Default( 0.0 ); >;
float3 DecodeVehicleNormal( float3 packedNormal )
{
	// Local VMATs pack the normal in RG. Mounted legacy materials supply RGB.
	return NorthlineSurface > 0.5 ? DecodeHemiOctahedronNormal( packedNormal.rg ) : DecodeNormal( packedNormal );
}
float GrimeCutout < Default( 0.0 ); >;
float NLWLettering < Default( 0.0 ); >;
float PrintedBody < Default( 0.0 ); >;
float NLWWheel < Attribute( "NLWWheel" ); Default( 0.0 ); >;
float GrimeSurface < Default( 0.0 ); >;
float ChromeMode < Default( 0.0 ); >;
float ChromeMaskIndex < Default( 0.0 ); >;
float ChromeRoughness < Default( 0.045 ); Range( 0.035, 0.30 ); UiGroup( "Chrome" ); >;

CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "Color", Default3( 1, 1, 1 ) );
CreateInputTexture2D( TextureNormal, Linear, 8, "NormalizeNormals", "_normal", "Normal", Default3( 0.5, 0.5, 1 ) );
CreateInputTexture2D( TextureRoughness, Linear, 8, "Inverse", "_rough", "Roughness", Default3( 0.5, 0.5, 0.5 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D g_tNormal < Channel( RGBA, HemiOctIsoRoughness_RG_B( TextureNormal, TextureRoughness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D PaintColor < Attribute( "PaintColor" ); SrgbRead( true ); >;
Texture2D PaintNormal < Attribute( "PaintNormal" ); SrgbRead( false ); >;
Texture2D SecondaryColor < Attribute( "SecondaryColor" ); SrgbRead( true ); >;
Texture2D SecondaryNormal < Attribute( "SecondaryNormal" ); SrgbRead( false ); >;
Texture2D TrimColor < Attribute( "TrimColor" ); SrgbRead( true ); >;
Texture2D TrimNormal < Attribute( "TrimNormal" ); SrgbRead( false ); >;
Texture2D CrumpledMetalNormal < Attribute( "CrumpledMetalNormal" ); SrgbRead( false ); >;
Texture2D CarDamageNormal < Attribute( "CarDamageNormal" ); SrgbRead( false ); >;
Texture2D MetalWrinkleNormal < Attribute( "MetalWrinkleNormal" ); SrgbRead( false ); >;
Texture2D DentNormal < Attribute( "DentNormal" ); SrgbRead( false ); >;
Texture2D CrumpledMetalHeight < Attribute( "CrumpledMetalHeight" ); SrgbRead( false ); >;
float PaintDamageMapsReady < Attribute( "PaintDamageMapsReady" ); Default( 0 ); >;
float MetalTrim < Default( 0.0 ); >;
float SecondaryPaint < Default( 0.0 ); >;
float GauntletBadgeBacking < Default( 0.0 ); >;
float4 NorthlineBodyPaintTint < Attribute( "NorthlineBodyPaintTint" ); Default4( 1, 1, 1, 1 ); >;
float4 SoilBasisX < Attribute( "SoilBasisX" ); Default4( 1, 0, 0, 0 ); >;
float4 SoilBasisY < Attribute( "SoilBasisY" ); Default4( 0, 1, 0, 0 ); >;
float4 SoilBasisZ < Attribute( "SoilBasisZ" ); Default4( 0, 0, 1, 0 ); >;
float4 SoilWheel0 < Attribute( "SoilWheel0" ); Default4( 0, 0, 0, 0 ); >;
float4 SoilWheel1 < Attribute( "SoilWheel1" ); Default4( 0, 0, 0, 0 ); >;
float4 SoilWheel2 < Attribute( "SoilWheel2" ); Default4( 0, 0, 0, 0 ); >;
float4 SoilWheel3 < Attribute( "SoilWheel3" ); Default4( 0, 0, 0, 0 ); >;
// One dynamic 6x1 RGBA16F texture per dirty vehicle. Slots 1..4 select a
// wheel, 5 is the body or a window, 0 uses no texture (e.g. detached wheels).
Texture2D NLWSoilMap < Attribute( "NLWSoilMap" ); SrgbRead( false ); >;
float NLWSoilSlot < Attribute( "NLWSoilSlot" ); Default( 0 ); >;

float MudSeed < Attribute( "MudSeed" ); Default( 0 ); >;
float4 SoilSteering < Attribute( "SoilSteering" ); Default4( 0, 0, 0, 0 ); >;
float3 SoilSteeringAxis < Attribute( "SoilSteeringAxis" ); Default3( 1, 0, 0 ); >;
float4 WheelMud < Attribute( "WheelMud" ); Default4( 0, 0, 0, 0 ); >;
float4 WheelMudAxis < Attribute( "WheelMudAxis" ); Default4( 0, 1, 0, 1 ); >;
float WheelMudWetness < Attribute( "WheelMudWetness" ); Default( 0 ); >;
float4 TrimForward < Attribute( "TrimForward" ); Default4( 1, 0, 0, 0 ); >;
float4 TrimLeft < Attribute( "TrimLeft" ); Default4( 0, 1, 0, 0 ); >;
float4 TrimUp < Attribute( "TrimUp" ); Default4( 0, 0, 1, 0 ); >;
float TrimCutMask < Attribute( "TrimCutMask" ); Default( 0 ); >;
float TrimCutKeepInside < Attribute( "TrimCutKeepInside" ); Default( 0 ); >;
float3 TrimMin0 < Attribute( "TrimMin0" ); >;
float3 TrimMax0 < Attribute( "TrimMax0" ); >;
float3 TrimMin1 < Attribute( "TrimMin1" ); >;
float3 TrimMax1 < Attribute( "TrimMax1" ); >;
float3 TrimMin2 < Attribute( "TrimMin2" ); >;
float3 TrimMax2 < Attribute( "TrimMax2" ); >;
float3 TrimMin3 < Attribute( "TrimMin3" ); >;
float3 TrimMax3 < Attribute( "TrimMax3" ); >;

float PaintDentCount < Attribute( "PaintDentCount" ); Default( 0.0 ); >;
float4 DentCrushA < Attribute( "DentCrushA" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCrushB < Attribute( "DentCrushB" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter0 < Attribute( "DentCenter0" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis0 < Attribute( "DentAxis0" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent0 < Attribute( "DentTangent0" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter1 < Attribute( "DentCenter1" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis1 < Attribute( "DentAxis1" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent1 < Attribute( "DentTangent1" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter2 < Attribute( "DentCenter2" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis2 < Attribute( "DentAxis2" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent2 < Attribute( "DentTangent2" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter3 < Attribute( "DentCenter3" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis3 < Attribute( "DentAxis3" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent3 < Attribute( "DentTangent3" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter4 < Attribute( "DentCenter4" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis4 < Attribute( "DentAxis4" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent4 < Attribute( "DentTangent4" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter5 < Attribute( "DentCenter5" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis5 < Attribute( "DentAxis5" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent5 < Attribute( "DentTangent5" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter6 < Attribute( "DentCenter6" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis6 < Attribute( "DentAxis6" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent6 < Attribute( "DentTangent6" ); Default4( 0, 0, 0, 0 ); >;
float4 DentCenter7 < Attribute( "DentCenter7" ); Default4( 0, 0, 0, 0 ); >;
float4 DentAxis7 < Attribute( "DentAxis7" ); Default4( 0, 0, 0, 0 ); >;
float4 DentTangent7 < Attribute( "DentTangent7" ); Default4( 0, 0, 0, 0 ); >;

float NLWScorched < Attribute( "NLWScorched" ); Default( 0.0 ); >;
float GrainHash( float3 p )
{
	p = frac( p * 0.1031 );
	p += dot( p, p.yzx + 33.33 );
	return frac( (p.x + p.y) * p.z );
}

float Grain( float3 p )
{
	float3 cell = floor( p );
	float3 f = frac( p );
	f = f * f * (3.0 - 2.0 * f);
	float a = lerp( GrainHash( cell ), GrainHash( cell + float3( 1, 0, 0 ) ), f.x );
	float b = lerp( GrainHash( cell + float3( 0, 1, 0 ) ), GrainHash( cell + float3( 1, 1, 0 ) ), f.x );
	float c = lerp( GrainHash( cell + float3( 0, 0, 1 ) ), GrainHash( cell + float3( 1, 0, 1 ) ), f.x );
	float d = lerp( GrainHash( cell + float3( 0, 1, 1 ) ), GrainHash( cell + 1.0 ), f.x );
	return lerp( lerp( a, b, f.y ), lerp( c, d, f.y ), f.z );
}

float SoilSpray( float3 p, float4 hub, float rearward, float forward, float lift, bool front )
{
	if ( rearward + forward <= 0.001 ) return 0.0;
	float3 q = (p - hub.xyz) / max( hub.w, 1.0 );
	float along = abs( q.x );
	float across = abs( q.y );
	if ( along > 7.6 || across > 4.1 || q.z > 3.35 ) return 0.0;

	float total = saturate( rearward + forward );
	float behind = 1.0 - smoothstep( -0.30, 0.82, q.x );
	float ahead = smoothstep( -0.82, 0.30, q.x );
	float directed = saturate( rearward * behind + forward * ahead );
	float travel = 1.0 - smoothstep( 2.6, 6.5 + lift, along );
	float side = 1.0 - smoothstep( 0.51, 1.63, across );
	float sill = travel * side * (1.0 - smoothstep( 0.02, 0.94 + lift * 0.40, q.z )) * directed * 0.76;
	// Close to the spinning tire, the arch and fender take thicker deposits than the door.
	float archRadius = length( float2( q.x * 0.83, q.z * 0.91 ) );
	float arch = (1.0 - smoothstep( 1.05, 2.47, archRadius )) * side
		* (1.0 - smoothstep( 1.64 + lift * 0.25, 2.67, q.z )) * (total * 0.50 + directed * 1.06);
	// Throw under the floor from both tracks, including the center of the underbody.
	float floor = (1.0 - smoothstep( -0.42, 0.65, q.z ))
		* (1.0 - smoothstep( 1.22, 3.92, across )) * travel * (total * 0.42 + directed * 0.55);
	float plumeHeight = 0.03 + lift * 1.50 + along * (0.17 - along * 0.051);
	float plume = (1.0 - smoothstep( 0.19, 0.79 + along * 0.075, abs( q.z - plumeHeight ) ))
		* (1.0 - smoothstep( 0.44, 2.22, across )) * travel * directed * (0.20 + 0.39 * lift);
	float hood = 0.0;
	if ( front )
	{
		float hoodRegion = smoothstep( -3.1, -1.05, q.x ) * (1.0 - smoothstep( 1.55, 3.8, q.x ));
		float hoodHeight = smoothstep( 0.52, 1.14, q.z ) * (1.0 - smoothstep( 2.55, 3.35, q.z ));
		hood = hoodRegion * hoodHeight * (1.0 - smoothstep( 0.76, 3.48, across ))
			* min( 1.0, directed + arch * 0.25 ) * lerp( 0.18, 0.50, lift );
	}
	return saturate( max( floor, max( hood, max( arch, sill ) + plume * 0.55 ) ) );
}

float2 BodyMudExposure( float3 p, float4 SoilBack, float4 SoilForward, float4 SoilLift, float4 SoilWetness )
{
	float4 exposure = float4(
		SoilSpray( p, SoilWheel0, SoilBack.x, SoilForward.x, SoilLift.x, true ),
		SoilSpray( p, SoilWheel1, SoilBack.y, SoilForward.y, SoilLift.y, true ),
		SoilSpray( p, SoilWheel2, SoilBack.z, SoilForward.z, SoilLift.z, false ),
		SoilSpray( p, SoilWheel3, SoilBack.w, SoilForward.w, SoilLift.w, false ) );
	float sum = dot( exposure, float4( 1, 1, 1, 1 ) );
	float peak = max( max( exposure.x, exposure.y ), max( exposure.z, exposure.w ) );
	return float2( saturate( peak + (sum - peak) * 0.42 ), dot( exposure, SoilWetness ) / max( sum, 0.0001 ) );
}

struct PaintDamage
{
	float Steel;
	float Primer;
	float Strain;
	float Height;
	float Scratches;
	float Abrasion;
	float ExposedCrease;
	float FoldShadow;
	float MapWeight;
	float2 PatternUv;
	float2 WrinkleUv;
};

// Cavity and oxide use the assembled panel frame, underneath the road film.
// Roof projection uses the assembled chassis bounds and rejects mirror caps.
#include "nlw_weather.slangh"

bool WithinTrim( float3 p, float3 lower, float3 upper )
{
	return all( p >= lower ) && all( p <= upper );
}

void ClipTrim( float3 rest )
{
	uint flags = (uint)TrimCutMask;
	if ( flags == 0 ) return;
	float4 r = float4( rest, 1.0 );
	float3 p = float3( dot( r, TrimForward ), dot( r, TrimLeft ), dot( r, TrimUp ) );
	bool inside = ((flags & 1) != 0 && WithinTrim( p, TrimMin0, TrimMax0 )) ||
		((flags & 2) != 0 && WithinTrim( p, TrimMin1, TrimMax1 )) ||
		((flags & 4) != 0 && WithinTrim( p, TrimMin2, TrimMax2 )) ||
		((flags & 8) != 0 && WithinTrim( p, TrimMin3, TrimMax3 ));
	clip( inside == (TrimCutKeepInside > 0.5) ? 1.0 : -1.0 );
}

float2 CrushFold( float across, float along, float halfLength, float width, float footprint )
{
	float ends = 1.0 - smoothstep( 0.31, 1.0, abs( along ) / halfLength );
	float thickness = width * lerp( 0.48, 1.0, ends );
	float filteredWidth = max( thickness, footprint );
	float edge = across / filteredWidth;
	float lip = exp2( -abs( edge - 0.29 ) * 2.8 );
	float trough = exp2( -abs( edge + 0.92 ) * 1.55 );
	return float2( lip - trough * 0.82, lip ) * ends * (thickness / filteredWidth);
}

float FoldTip( float across, float along, float halfLength, float width )
{
	float distanceAlongFold = abs( along ) / halfLength;
	float tip = smoothstep( 0.66, 0.80, distanceAlongFold ) * (1.0 - smoothstep( 0.88, 1.04, distanceAlongFold ));
	float taper = lerp( 1.0, 0.45, saturate( (distanceAlongFold - 0.68) * 2.8 ) );
	return tip * (1.0 - smoothstep( 0.18, 1.0, abs( across ) / (width * taper) ));
}

float ScratchStreaks( float2 uv, float2 density, float seed, float footprint )
{
	float2 grid = uv * density;
	float2 cell = floor( grid );
	float variation = GrainHash( float3( cell, seed ) );
	float offset = GrainHash( float3( cell, seed + 3.17 ) );
	float slope = GrainHash( float3( cell, seed + 9.43 ) ) - 0.5;
	float2 local = frac( grid ) - 0.5 - float2( variation - 0.5, offset - 0.5 ) * float2( 0.17, 0.40 );
	float halfLength = lerp( 0.17, 0.40, offset );
	float taper = 1.0 - smoothstep( halfLength * 0.32, halfLength, abs( local.x ) );
	float width = lerp( 0.032, 0.102, variation ) * lerp( 0.48, 1.0, taper );
	float pixelWidth = footprint * density.y;
	// Filter in the cross-stripe direction and reduce contrast as the line falls below a pixel.
	float aa = max( 0.015, min( 0.16, pixelWidth * 0.48 ) );
	float across = abs( local.y + local.x * slope * 0.38 );
	float stroke = 1.0 - smoothstep( max( 0.0, width - aa ), width + aa, across );
	float coverage = width / max( width, pixelWidth * 0.48 );
	return taper * stroke * coverage * smoothstep( 0.15, 0.46, offset ) * (1.0 - smoothstep( 0.37, 0.95, pixelWidth ));
}

void AddDent( float3 position, float3 normal, float3 view, float pixelSize, float4 center, float4 impact, float4 tangent, float crush,
	inout PaintDamage damage )
{
	float radius = max( center.w, 1.0 );
	float3 offset = position - center.xyz;
	float3 inward = impact.xyz;
	float depth = dot( offset, inward );
	float buckled = smoothstep( 0.37, 0.98, crush );
	float shell = lerp( clamp( radius * 0.13, 2.4, 5.5 ), clamp( radius * 0.38, 9.0, 19.0 ), buckled );
	float innerShell = shell + min( impact.w * 0.56, lerp( 6.0, 12.0, buckled ) );
	if ( depth < -shell || depth > innerShell || dot( offset, offset ) > radius * radius * 4.9 ) return;

	// The panel normal bounds the projection. The projected contact velocity orients the metal.
	float facing = smoothstep( lerp( 0.32, 0.06, buckled ), lerp( 0.82, 0.63, buckled ), dot( normal, -inward ) );
	float depthMask = (1.0 - smoothstep( shell * lerp( 0.28, 0.66, buckled ), shell, -depth ))
		* (1.0 - smoothstep( innerShell * lerp( 0.40, 0.70, buckled ), innerShell, depth ));
	float contact = facing * depthMask;
	if ( contact <= 0.001 ) return;
	float seed = floor( tangent.w );
	float sweep = frac( tangent.w );
	float load = saturate( 0.09 + impact.w / (radius * 0.34) );
	float spread = smoothstep( 0.42, 0.96, load );
	float3 rise = cross( tangent.xyz, inward );
	float2 extent = radius * float2( lerp( 0.68, 0.98, sweep ), lerp( 0.49, 0.33, sweep ) );
	extent *= lerp( float2( 1.0, 1.0 ), float2( 1.22, 1.38 ), buckled );
	float2 p = float2( dot( offset, tangent.xyz ), dot( offset, rise ) ) / extent;
	p.x -= sweep * 0.25;
	if ( dot( p, p ) > 2.25 ) return;
	// Follow the viewing ray into the virtual bowl. Keep the offset inside the original panel projection.
	float viewAlignment = dot( view, -inward );
	float parallaxBowl = saturate( 1.0 - dot( p, p ) );
	float virtualDepth = radius * lerp( 0.021, 0.090, buckled ) * parallaxBowl * parallaxBowl * contact * load;
	float2 panelView = float2( dot( view, tangent.xyz ), dot( view, rise ) );
	float2 parallax = panelView * virtualDepth / (max( viewAlignment, 0.40 ) * extent);
	p -= clamp( parallax, -0.16, 0.16 ) * smoothstep( 0.12, 0.45, viewAlignment );
	float2 warped = p + float2(
		Grain( float3( p * 1.95, seed + 4.0 ) ) - 0.5,
		Grain( float3( p * 2.62, seed + 12.0 ) ) - 0.5 ) * (0.13 + spread * 0.20);
	float distanceToHit = length( warped );
	float rim = (1.0 - smoothstep( 0.49, 0.96 + spread * 0.25, distanceToHit )) * contact;
	if ( rim <= 0.001 ) return;

	// The panel caves in unevenly and buckles at the shoulders of the impact.
	float2 bowl = float2( warped.x + warped.y * 0.30, warped.y + 0.19 * warped.x * abs( warped.x ) );
	float basin = pow( saturate( 1.0 - dot( bowl, bowl ) ), 2.15 ) * contact;
	float2 pocket = (bowl + float2( 0.20, 0.05 )) / float2( lerp( 0.48, 0.61, sweep ), 0.53 );
	float core = pow( saturate( 1.0 - dot( pocket, pocket ) ), 2.0 ) * contact;
	float2 fold = warped * float2( 1.43, 1.38 );
	float footprint = pixelSize / extent.y;
	float foldFootprint = footprint * 1.43;
	float kink = (Grain( float3( fold * float2( 3.2, 2.2 ), seed + 21.0 ) ) - 0.5) * 0.09;
	float skew = GrainHash( float3( seed, 3.0, 9.0 ) ) - 0.5;
	float mainAcross = fold.x + 0.38 + fold.y * (0.42 + skew * 0.40) + 0.72 * fold.y * abs( fold.y ) + kink;
	float2 main = CrushFold( mainAcross, fold.y + 0.07, 0.74, 0.075, foldFootprint );
	float2 side = CrushFold( fold.x - 0.32 - fold.y * (0.81 + skew * 0.31)
		+ 0.36 * fold.y * fold.y - kink * 0.66, fold.y + 0.24, 0.57, 0.058, foldFootprint );
	float2 lower = CrushFold( fold.y - 0.48 + fold.x * (0.25 + sweep * 0.27)
		+ 0.42 * fold.x * abs( fold.x ) + kink, fold.x - 0.17, 0.73, 0.072, foldFootprint );
	float2 branch = CrushFold( fold.y + 0.235 + fold.x * (0.82 - skew * 0.32) + kink * 0.52,
		fold.x + 0.38, 0.32, 0.045, foldFootprint );
	float relief = main.x + side.x * 0.66 + spread * (lower.x * 0.74 + branch.x * 0.42);
	float crease = rim * max( max( main.y, side.y * 0.70 ), spread * max( lower.y * 0.67, branch.y * 0.44 ) );
	float height = extent.x * load * (-0.083 * basin - 0.063 * core + 0.036 * relief * rim);
	float crushedFace = 0.0;
	float crushedEdge = 0.0;
	float tip = FoldTip( mainAcross, fold.y + 0.07, 0.74, 0.082 ) * rim * 0.33;
	float crest = rim * smoothstep( 0.51, 0.90, max( main.y, lower.y * 0.88 ) ) * 0.54;
	if ( buckled > 0.0 )
	{
		// Intersecting planar flanks give a compressed panel facets and hinge lines.
		float2 q = lerp( p, warped, 0.23 ) * float2( 1.34, 1.27 ) + float2( 0.10, -0.07 );
		float detailFootprint = footprint * 1.34;
		q.x += q.y * skew * 0.75;
		float shape = max( max( 0.96 * q.x + 0.52 * q.y, -0.80 * q.x - 0.70 * q.y ),
			max( -0.34 * q.x + 1.32 * q.y, 0.50 * q.x - 1.36 * q.y ) );
		crushedFace = saturate( 1.0 - shape * 1.23 );
		float2 pinch = q - float2( -0.15, 0.08 );
		float notch = saturate( 1.0 - max( abs( pinch.x + 0.59 * pinch.y ) * 2.9, abs( pinch.y - pinch.x * 0.51 ) * 2.15 ) );
		float diagonalAcross = q.y + q.x * (0.66 + skew * 0.39) - 0.18 + kink * 0.26;
		float returnAcross = q.y - q.x * (0.69 - skew * 0.23) + 0.39 - kink * 0.33;
		float2 diagonal = CrushFold( diagonalAcross, q.x + 0.14, 0.79, 0.070, detailFootprint );
		float2 returnFold = CrushFold( returnAcross, q.x - 0.16, 0.66, 0.056, detailFootprint );
		float2 split = CrushFold( diagonalAcross + 0.12 + q.x * 0.38, q.x + 0.37, 0.23, 0.038, detailFootprint );
		float2 corner = CrushFold( returnAcross - 0.13 + q.x * 0.26, q.x - 0.39, 0.20, 0.028, detailFootprint );
		float shoulder = exp2( -abs( shape - 0.69 ) * 17.0 ) * smoothstep( 0.15, 0.75, abs( q.x - q.y ) );
		crushedEdge = max( max( diagonal.y, returnFold.y * 0.75 ), shoulder * 0.76 ) * rim * buckled;
		float peak = max( max( diagonal.y, returnFold.y ), max( split.y * 0.88, shoulder * 0.88 ) );
		crest = max( crest * (1.0 - buckled * 0.60 ), smoothstep( 0.30, 0.85, peak ) * rim * buckled );
		float buckleHeight = -0.24 * crushedFace - 0.16 * notch + 0.075 * diagonal.x + 0.057 * returnFold.x
			+ 0.031 * split.x + 0.023 * corner.x + 0.038 * shoulder;
		height = lerp( height, extent.x * (buckleHeight * rim - 0.039 * basin), buckled * 0.98 );
		float peelingTips = max( FoldTip( diagonalAcross, q.x + 0.14, 0.79, 0.100 ),
			FoldTip( returnAcross, q.x - 0.16, 0.66, 0.082 ) * 0.83 );
		tip = max( tip, peelingTips * rim * buckled );
	}
	damage.Height += height * (1.0 - saturate( damage.Strain ) * 0.38);

	// Sliding along the panel leaves broken, narrow scrapes parallel to the travel direction.
	float flakes = Grain( float3( warped * float2( 34.0, 49.0 ), seed + 18.0 ) );
	float scratchDetail = 1.0 - smoothstep( 0.14, 0.54, footprint * 49.0 );
	float wear = crease * smoothstep( 0.55, 0.96, load ) * lerp( 0.42, smoothstep( 0.34, 0.72, flakes ), scratchDetail );
	float patches = Grain( float3( warped * float2( 7.0, 13.0 ), seed + 61.0 ) );
	float scuffed = smoothstep( 0.40, 0.72, patches ) * max( crease, core * 0.87 ) * smoothstep( 0.28, 0.86, load );
	float chips = scuffed * lerp( 0.21, smoothstep( 0.51, 0.81, flakes ), scratchDetail );
	float2 scratchUv = lerp( p, warped, 0.38 );
	float trackY = scratchUv.y + 0.095 * scratchUv.x * scratchUv.x - 0.075 * scratchUv.x;
	float track = smoothstep( -0.67, -0.36, scratchUv.x ) * (1.0 - smoothstep( 0.73, 1.19, scratchUv.x ));
	track *= 1.0 - smoothstep( 0.19, 0.56, abs( trackY ) );
	float scrape = track * smoothstep( 0.16, 0.80, sweep ) * rim * (0.36 + load * 0.64);
	float2 trail = float2( scratchUv.x, trackY );
	float travelMarks = ScratchStreaks( trail, float2( 4.7, 23.0 ), seed + 49.0, footprint )
		+ ScratchStreaks( trail + float2( 0.038, -0.063 ), float2( 9.2, 44.0 ), seed + 52.0, footprint ) * 0.72;
	float2 crossMarks = float2( scratchUv.x - scratchUv.y * 0.56, scratchUv.y + scratchUv.x * (0.58 + skew * 0.30) );
	float impactMarks = ScratchStreaks( crossMarks, float2( 6.2, 21.0 ), seed + 57.0, footprint );
	float contactMarks = rim * saturate( basin * 0.69 + core * 0.50 + max( crest, crushedEdge ) * 0.64 ) * load;
	float scratches = saturate( scrape * travelMarks * 0.94 + contactMarks * impactMarks * 0.83 );
	float tornPaint = crushedEdge * lerp( 0.43, smoothstep( 0.46, 0.81, flakes ), scratchDetail );
	wear = max( max( wear + chips * 0.49, scratches * 0.72 ), tornPaint * 0.90 );
	float flakeIslands = Grain( float3( warped * float2( 25.0, 29.0 ), seed + 75.0 ) );
	float flakesAtTip = lerp( smoothstep( 0.27, 0.74, flakeIslands ), smoothstep( 0.29, 0.72, flakes ), scratchDetail );
	float crestGaps = Grain( float3( warped * float2( 9.0, 13.0 ), seed + 83.0 ) );
	float peeledLine = crest * smoothstep( 0.26, 0.72, crestGaps ) * lerp( 0.54, 1.18, flakesAtTip );
	float peeling = max( peeledLine, tip * (0.45 + flakesAtTip * 0.69) ) * smoothstep( 0.46, 0.94, load );
	float bareCrease = smoothstep( 0.29, 0.67, peeling );
	damage.ExposedCrease = max( damage.ExposedCrease, bareCrease );
	damage.Steel = max( damage.Steel, max( smoothstep( 0.46, 0.84, wear ), bareCrease ) );
	damage.Primer = max( damage.Primer, max( smoothstep( 0.28, 0.68, wear ), smoothstep( 0.13, 0.47, peeling ) ) );
	damage.Scratches = max( damage.Scratches, scratches );
	damage.Abrasion = max( damage.Abrasion, max( scuffed, crushedEdge * 0.63 + crushedFace * rim * buckled * patches * 0.12 ) );
	damage.Strain = max( damage.Strain, load * rim );
	float shadow = load * (basin * 0.38 + core * 0.26 + max( -relief, 0.0 ) * rim * 0.24);
	damage.FoldShadow = max( damage.FoldShadow, max( shadow, crushedFace * rim * buckled * 0.92 ) );

	float mapWeight = rim * load * (0.05 + 0.30 * crease);
	if ( mapWeight > damage.MapWeight )
	{
		damage.MapWeight = mapWeight;
		damage.PatternUv = warped * float2( 0.80, 1.04 ) + 0.5;
		damage.WrinkleUv = float2( warped.x * 0.91 + kink, warped.y * 0.92 + warped.x * 0.28 );
	}
}

PaintDamage EvaluateDamage( float3 position, float3 normal )
{
	PaintDamage damage = (PaintDamage)0;
	float pixelSize = max( length( ddx( position ) ), length( ddy( position ) ) );
	uint count = min( (uint)PaintDentCount, 8u );
	[branch] if ( count == 0 ) return damage;
	float3 view = CalculatePositionToCameraDirWs( position );
	float4 centers[8] = { DentCenter0, DentCenter1, DentCenter2, DentCenter3, DentCenter4, DentCenter5, DentCenter6, DentCenter7 };
	float4 axes[8] = { DentAxis0, DentAxis1, DentAxis2, DentAxis3, DentAxis4, DentAxis5, DentAxis6, DentAxis7 };
	float4 tangents[8] = { DentTangent0, DentTangent1, DentTangent2, DentTangent3, DentTangent4, DentTangent5, DentTangent6, DentTangent7 };
	float crush[8] = { DentCrushA.x, DentCrushA.y, DentCrushA.z, DentCrushA.w, DentCrushB.x, DentCrushB.y, DentCrushB.z, DentCrushB.w };
	[loop] for ( uint index = 0; index < count; ++index )
		AddDent( position, normal, view, pixelSize, centers[index], axes[index], tangents[index], crush[index], damage );
	return damage;
}

float3 FoldNormal( float3 position, float3 normal, float height )
{
	float3 dx = ddx( position );
	float3 dy = ddy( position );
	float3 nx = cross( dy, normal );
	float3 ny = cross( normal, dx );
	float det = dot( dx, nx );
	float3 gradient = (ddx( height ) * nx + ddy( height ) * ny ) * sign( det ) / max( abs( det ), 0.00001 );
	gradient *= 1.15 / max( 1.15, length( gradient ) );
	return normalize( normal - gradient );
}

float2 SampleFactoryFinish( float3 rest )
{
	// A 24-inch repeat gives a consistent grain across panels and across imported UV layouts.
	float3 p = rest / 24.0;
	float3 weights = abs( cross( ddx( p ), ddy( p ) ) );
	weights /= max( max( weights.x, max( weights.y, weights.z ) ), 1e-12 );
	weights *= weights;
	weights /= max( dot( weights, float3( 1.0, 1.0, 1.0 ) ), 1e-6 );
	return FactoryFinishMap.Sample( g_sAniso, p.yz ).rg * weights.x
		+ FactoryFinishMap.Sample( g_sAniso, p.zx ).rg * weights.y
		+ FactoryFinishMap.Sample( g_sAniso, p.xy ).rg * weights.z;
}

struct MudLayer
{
	float Coverage;
	float Wetness;
	float Grain;
	float Height;
};

float2 TurnMudSample( float2 uv, float index )
{
	float2 rotated = frac( index * 0.5 ) > 0.25 ? float2( -uv.y, uv.x ) : uv;
	return frac( index * 0.25 ) >= 0.5 ? -rotated : rotated;
}

float3 SampleMudProjection( float2 uv, float2 dx, float2 dy, float index, float blend, float phase )
{
	// Adjacent noise bands share one transformed sample so rotation changes blend across the panel.
	float first = index + phase;
	float second = first + 1.0;
	float2 spread = float2( 0.75487766, 0.56984029 );
	float2 uvA = TurnMudSample( uv, first ) + frac( spread * (first + MudSeed * 37.0) );
	float2 uvB = TurnMudSample( uv, second ) + frac( spread * (second + MudSeed * 37.0) );
	float3 a = RoadMudMap.SampleGrad( g_sAniso, uvA, TurnMudSample( dx, first ), TurnMudSample( dy, first ) ).rgb;
	float3 b = RoadMudMap.SampleGrad( g_sAniso, uvB, TurnMudSample( dx, second ), TurnMudSample( dy, second ) ).rgb;
	float seam = blend + (b.r - a.r) * (0.68 * blend * (1.0 - blend));
	return lerp( a, b, smoothstep( 0.16, 0.84, seam ) );
}

float3 SampleMud( float3 p, float3 dx, float3 dy )
{
	float3 weights = abs( cross( dx, dy ) );
	// At range use the dominant face instead of three pairs of rotated tiles.
	[branch] if ( NorthlineDetail > 1.5 )
	{
		if ( weights.z >= max( weights.x, weights.y ) )
			return NorthlineSampleGrad( RoadMudMap, p.xy, dx.xy, dy.xy ).rgb;
		if ( weights.y >= weights.x )
			return NorthlineSampleGrad( RoadMudMap, p.zx, dx.zx, dy.zx ).rgb;
		return NorthlineSampleGrad( RoadMudMap, p.yz, dx.yz, dy.yz ).rgb;
	}
	weights /= max( max( weights.x, max( weights.y, weights.z ) ), 1e-12 );
	weights *= weights;
	weights /= max( dot( weights, float3( 1.0, 1.0, 1.0 ) ), 1e-6 );
	float tile = Grain( p * 0.85 + float3( 4.1, 13.7, 9.4 ) + MudSeed * 17.0 ) * 11.0;
	float index = floor( tile );
	float blend = frac( tile );
	// Each face costs two anisotropic reads. Skip projections below one
	// 8-bit colour step and preserve the blend on curved panels.
	weights = max( weights - 0.003, 0.0 );
	weights /= max( dot( weights, float3( 1, 1, 1 ) ), 1e-6 );
	float3 mud = 0.0;
	[branch] if ( weights.x > 0.0 ) mud += SampleMudProjection( p.yz, dx.yz, dy.yz, index, blend, 0.0 ) * weights.x;
	[branch] if ( weights.y > 0.0 ) mud += SampleMudProjection( p.zx, dx.zx, dy.zx, index, blend, 7.0 ) * weights.y;
	[branch] if ( weights.z > 0.0 ) mud += SampleMudProjection( p.xy, dx.xy, dy.xy, index, blend, 17.0 ) * weights.z;
	return mud;
}

MudLayer DepositMud( float amount, float wetness, float3 pattern )
{
	MudLayer layer;
	float threshold = lerp( 0.84, 0.13, sqrt( amount ) );
	float splatter = smoothstep( threshold - 0.065, threshold + 0.065, pattern.r );
	float baseFilm = pow( amount, 2.45 ) * lerp( 0.42, 0.76, pattern.g );
	layer.Coverage = 1.0 - (1.0 - splatter * smoothstep( 0.008, 0.18, amount )) * (1.0 - baseFilm);
	layer.Grain = pattern.g;
	layer.Wetness = wetness * lerp( 0.36, 1.0, splatter * 0.71 + pattern.b * 0.29 );
	layer.Height = layer.Coverage * (0.008 + pattern.b * 0.069);
	return layer;
}

MudLayer BodyMud( PixelInput i )
{
	[branch] if ( NLWSoilSlot < 4.5 ) return (MudLayer)0;
	float4 SoilBack = NLWSoilMap.Load( int3( 0, 0, 0 ) );
	float4 SoilForward = NLWSoilMap.Load( int3( 1, 0, 0 ) );
	float4 SoilWetness = NLWSoilMap.Load( int3( 2, 0, 0 ) );
	float4 SoilLift = NLWSoilMap.Load( int3( 3, 0, 0 ) );
	[branch] if ( dot( SoilBack + SoilForward, float4( 1, 1, 1, 1 ) ) <= 0.004 ) return (MudLayer)0;
	float4 r = float4( i.BodyPosition, 1.0 );
	float3 p = float3( dot( r, SoilBasisX ), dot( r, SoilBasisY ), dot( r, SoilBasisZ ) );
	float3 tile = p / float3( 52.0, 33.0, 30.0 );
	float3 dx = ddx( tile );
	float3 dy = ddy( tile );
	float2 exposure = BodyMudExposure( p, SoilBack, SoilForward, SoilLift, SoilWetness );
	// A common film reaches every panel, including the roof and the far bumper.
	// Keep the wheel spray directional, but remove the hard four-cone falloff.
	float4 load = saturate( SoilBack + SoilForward );
	float total = dot( load, float4( 0.25, 0.25, 0.25, 0.25 ) );
	float wet = dot( load, SoilWetness ) / max( 4.0 * total, 0.001 );
	float coat = total * 0.44;
	exposure.y = lerp( wet, exposure.y, smoothstep( 0.0, 0.48, exposure.x ) );
	exposure.x = coat + (1.0 - coat) * exposure.x * 0.81;
	if ( SoilSteering.w > 0.0 )
	{
		// Some imported steering wheels share the exterior trim atlas.
		float3 offset = i.FrameMetric - SoilSteering.xyz;
		float depth = dot( offset, SoilSteeringAxis );
		float radius = length( offset - depth * SoilSteeringAxis );
		float rim = smoothstep( SoilSteering.w * 1.20, SoilSteering.w * 1.43, radius );
		exposure.x *= max( rim, smoothstep( 3.2, 5.2, abs( depth ) ) );
	}
	if ( exposure.x < 0.008 ) return (MudLayer)0;
	float3 pattern = SampleMud( tile, dx, dy );
	float patchiness = lerp( 0.66, 1.19, Grain( p * float3( 0.064, 0.105, 0.14 ) + 7.0 + MudSeed * 11.0 ) );
	patchiness = lerp( patchiness, 1.0, smoothstep( 0.65, 1.0, exposure.x ) * 0.74 );
	MudLayer layer = DepositMud( saturate( exposure.x * patchiness ), exposure.y, pattern );
	float film = min( total, exposure.x / 0.44 ) * (0.17 + 0.19 * pattern.g);
	layer.Coverage += (1.0 - layer.Coverage) * film;
	return layer;
}

float WheelRadiusFraction( float3 p )
{
	return length( p - dot( p, WheelMudAxis.xyz ) * WheelMudAxis.xyz );
}

MudLayer WheelGrime( float3 rest, bool rubber )
{
	float tireLoad = WheelMud.w;
	float tireWater = WheelMudWetness;
	[branch] if ( NLWSoilSlot > 0.5 && NLWSoilSlot < 4.5 )
	{
	    int wheel = clamp( int( NLWSoilSlot ) - 1, 0, 3 );
	    tireLoad = NLWSoilMap.Load( int3( 4, 0, 0 ) )[wheel];
	    tireWater = NLWSoilMap.Load( int3( 5, 0, 0 ) )[wheel];
	}
	[branch] if ( tireLoad <= 0.006 ) return (MudLayer)0;
	float3 p = (rest - WheelMud.xyz) / max( WheelMudAxis.w, 1.0 );
	float radius = WheelRadiusFraction( p );
	float edge = smoothstep( 0.42, 0.95, radius );
	float amount = tireLoad * (rubber ? lerp( 0.40, 1.0, edge ) : lerp( 0.20, 0.72, edge ));
	float3 tile = p * 0.65 + float3( 0.31, 0.19, 0.42 );
	float3 pattern = SampleMud( tile, ddx( tile ), ddy( tile ) );
	return DepositMud( amount, tireWater, pattern );
}

void ApplyMud( inout Material m, MudLayer dirt )
{
	float3 dryEarth = lerp( float3( 0.032, 0.024, 0.018 ), float3( 0.116, 0.084, 0.058 ), dirt.Grain );
	float3 wetEarth = dryEarth * float3( 0.43, 0.47, 0.50 );
	m.Albedo = lerp( m.Albedo, lerp( dryEarth, wetEarth, dirt.Wetness ), dirt.Coverage );
	m.Metalness *= 1.0 - dirt.Coverage;
	float dryRoughness = lerp( 0.84, 0.97, dirt.Grain );
	float wetRoughness = lerp( 0.40, 0.61, dirt.Grain );
	m.Roughness = lerp( m.Roughness, lerp( dryRoughness, wetRoughness, dirt.Wetness ), dirt.Coverage );
	m.AmbientOcclusion *= 1.0 - dirt.Coverage * (1.0 - dirt.Grain) * 0.22;
}

void ApplyChrome( inout Material m, float4 source, float coverage )
{
	float tone = dot( source.rgb, float3( 0.2126, 0.7152, 0.0722 ) );
	float3 chrome = lerp( float3( 0.53, 0.55, 0.57 ), float3( 0.84, 0.85, 0.86 ), saturate( tone * 1.7 ) );
	m.Albedo = lerp( m.Albedo, chrome, coverage );
	m.Metalness = lerp( m.Metalness, 0.99, coverage );
	// The depth-normals pass feeds this roughness to the engine's screen-space reflections.
	m.Roughness = lerp( m.Roughness, max( 0.085, ChromeRoughness ) + (1.0 - source.a) * 0.045, coverage );
}

void SharpenChromeReflection( inout Material m, float coverage )
{
	#if ( S_MODE_DEPTH == 0 )
	float roughness = AdjustRoughnessByGeometricNormal( m.Roughness.xx, m.Normal ).x;
	[branch] if ( coverage > 0.04 && roughness < 0.20 && !ToolsVis::WantsToolsVis() && DynamicReflections::IsEnabled() )
	{
		// Replace part of the filtered reflection with the sharpest resolved scene color.
		float4 crisp = DynamicReflections::Sample( m.ScreenPosition.xy, 0.0 );
		float4 filtered = DynamicReflections::Sample( m.ScreenPosition.xy, sqrt( roughness ) );
		float confidence = min( crisp.a, filtered.a );
		float3 toEye = CalculatePositionToCameraDirWs( m.WorldPosition );
		float3 specular = lerp( float3( 0.04, 0.04, 0.04 ), m.Albedo, m.Metalness );
		float3 brdf = CalcBRDFReflectionFactor( saturate( dot( toEye, m.Normal ) ), roughness, specular );
		float weight = coverage * confidence * (1.0 - smoothstep( 0.09, 0.20, roughness ));
		m.Emission += (crisp.rgb - filtered.rgb) * brdf * m.AmbientOcclusion * weight;
	}
	#endif
}

float NLWScorchCoverage( PixelInput i, float patches, float flakes )
{
	float4 r = float4( i.BodyPosition, 1.0 );
	float3 p = float3( dot( r, SoilBasisX ), dot( r, SoilBasisY ), dot( r, SoilBasisZ ) );
	float4 front = (SoilWheel0 + SoilWheel1) * 0.5;
	float4 rear = (SoilWheel2 + SoilWheel3) * 0.5;
	float3 hood = front.xyz + float3( 0, 0, front.w * 1.35 );
	float hoodDistance = length( (p - hood) * float3( 0.84, 0.80, 1.0 ) );
	front.y += abs( SoilWheel0.y - SoilWheel1.y ) * 0.5;
	rear.y += abs( SoilWheel2.y - SoilWheel3.y ) * 0.5;
	p.y = abs( p.y );
	float frontDistance = length( p - front.xyz - float3( 0, 0, front.w * 0.72 ) );
	float rearDistance = length( p - rear.xyz - float3( 0, 0, rear.w * 0.72 ) );
	float span = max( abs( front.x - rear.x ) * 0.52, 36.0 );
	float travel = saturate( min( hoodDistance, min( frontDistance, rearDistance ) ) / span );
	float edge = (patches - 0.5) * 0.26 + (flakes - 0.5) * 0.12;
	float onset = clamp( 0.07 + 0.68 * travel + edge, 0.055, 0.91 );
	return smoothstep( -0.055, 0.085, NLWScorched - onset );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	NorthlineClipOutlet( i.NorthlineCut );
	clip( 0.5 - TrimHideGeometry );
	ClipTrim( i.RestPosition );
	Material m = Material::Init( i );
	float2 uv = i.vTextureCoords.xy;
	if ( GauntletBadgeBacking > 0.5 )
	{
		// The hood emblem has a separate backing mesh in this shared material slot.
		bool badgeLocation = all( abs( i.RestPosition - float3( 0.0, 104.74, 19.7 ) ) < float3( 2.15, 1.83, 1.58 ) );
		clip( badgeLocation ? -1.0 : 1.0 );
	}
	[branch] if ( NLWScorched >= 1.0 )
	{
		if ( GrimeCutout > 0.5 ) clip( NorthlineSample( g_tColor, uv ).a - 0.45 );
	}
	else if ( GrimeSurface > 0.5 || NLWWheel > 0.5 )
	{
		bool wheel = GrimeSurface > 1.5 || NLWWheel > 0.5;
		bool rubber = GrimeSurface > 1.5 && GrimeSurface < 2.5;
		float4 original = NorthlineSample( g_tColor, uv );
		if ( GrimeCutout > 0.5 ) clip( original.a - 0.45 );
		m.Albedo = original.rgb;
		m.Normal = normalize( i.vNormalWs );
		[branch] if ( NorthlineDetail < 1.5 )
			m.Normal = TransformNormal( DecodeVehicleNormal( NorthlineSample( g_tNormal, uv ).rgb ),
				i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
		float wheelRadius = WheelRadiusFraction( (i.RestPosition - WheelMud.xyz) / max( WheelMudAxis.w, 1.0 ) );
		float tread = rubber ? smoothstep( 0.57, 0.78, wheelRadius ) : 0.0;
		m.Metalness = wheel ? lerp( 0.64, 0.0, tread ) : 0.20;
		m.Roughness = wheel ? lerp( 0.34, 0.80, tread ) : 0.53;
		if ( GrimeRmaIndex > 0.0 )
		{
			float3 rma = NorthlineSample( Bindless::GetTexture2D( (int)GrimeRmaIndex ), uv ).rgb;
			m.Roughness = rma.r;
			m.Metalness = rma.g;
			m.AmbientOcclusion = rma.b;
		}
		float chrome = 0.0;
		if ( wheel && NorthlineSurface > 0.5 )
		{
			NorthlineWheelFinish( m, uv, wheelRadius, NorthlineWheelAtlas > 0.5 );
			NorthlineCustomizeWheel( m, uv, i.RestPosition, i.vNormalWs, i.vPositionWs, NorthlineWheelAtlas > 0.5 );
		}
		else if ( ChromeMode > 3.5 )
		{
			// Brushed aluminium and galvanised parts retain the source grain.
			m.Metalness = 0.83;
			m.Roughness = 0.32;
		}
		else if ( ChromeMode > 0.5 )
		{
			// Alpha values below the chrome range are also used by satin trim and painted parts.
			float atlasMask = smoothstep( 0.70, 0.92, original.a );
			chrome = 1.0;
			if ( ChromeMode < 1.5 )
				chrome = atlasMask;
			else if ( ChromeMode > 2.5 )
				chrome = rubber ? (1.0 - tread) * atlasMask : atlasMask * smoothstep( 0.62, 0.95, m.Metalness );
			if ( ChromeMaskIndex > 0.0 )
				chrome *= NorthlineSample( Bindless::GetTexture2D( (int)ChromeMaskIndex ), uv ).r;
			ApplyChrome( m, original, chrome );
		}
		float patina = 0.0;
		if ( PrintedBody > 0.5 )
		{
			float finish = 1.0;
			patina = NorthlinePatina( m, i, EvaluateDamage( m.WorldPosition, normalize( i.vNormalWs ) ), finish );
		}
		MudLayer dirt = wheel ? WheelGrime( i.RestPosition, rubber ) : BodyMud( i );
		m.Normal = normalize( lerp( m.Normal, i.vNormalWs, chrome * (1.0 - dirt.Coverage) * 0.76 ) );
		ApplyMud( m, dirt );
		m.Normal = FoldNormal( i.vPositionWithOffsetWs, m.Normal, dirt.Height + patina * (1.0 - dirt.Coverage) );
		SharpenChromeReflection( m, chrome * (1.0 - dirt.Coverage) );
	}
	else
	{
		PaintDamage damage = EvaluateDamage( m.WorldPosition, normalize( i.vNormalWs ) );
		bool metalTrim = MetalTrim > 0.5;
		bool secondary = SecondaryPaint > 0.5;
		float3 paint = NorthlineSample( g_tColor, uv ).rgb * i.vVertexColor.rgb;
		// Printed panels share factory clear coat, film, soil and deformation.
		// Keep the sheet's calibrated colours independent of the spawn palette.
		bool printed = PrintedBody > 0.5;
		if ( printed && GrimeColorIndex > 0.0 )
			paint = NorthlineSample( Bindless::GetTexture2DSrgb( (int)GrimeColorIndex ), uv ).rgb;
		// Police sign sheet 2 shares the roof with inset trunk and bumper faces.
		// These are real panels, so keep them opaque and match the black body paint.
		if ( PrintedBody > 1.5 && i.RestPosition.z < 1.0 )
			paint = float3( 0.0052, 0.0056, 0.0086 );
		float coatCoverage = 0.0;
		float coatHeight = 0.0;
		float flakes = 0.0;
		if ( !metalTrim )
		{
			float3 pigment = NorthlineBodyPaintTint.rgb;
			if ( NorthlineSurface > 0.5 )
			{
				// The palette is display RGB. Compress bright finishes uniformly to retain their hue.
				float peak = max( pigment.r, max( pigment.g, pigment.b ) );
				pigment = pow( saturate( pigment / (1.0 + 0.78 * peak * peak) ), 2.2 ) * 0.84 + 0.003;
			}
			if ( !printed ) paint *= pigment;
			else if ( NLWLettering > 4.5 )
			{
				// RUNE stores tint coverage in alpha. The artwork itself is opaque.
				paint = lerp( paint, paint * pigment, NorthlineSample( g_tColor, uv ).a );
			}
			else if ( NLWLettering > 3.5 )
			{
				// Keep the green bands, dark markings and exposed metal through a respray.
				float enamel = smoothstep( 0.1, 0.42, paint.r - paint.b ) * smoothstep( 0.04, 0.17, paint.g - paint.b );
				if ( NorthlineBodyPaintTint.w < 0.5 ) paint = lerp( paint, pigment * (0.45 + paint.r), enamel );
			}
			else if ( NLWLettering > 0.5 && NorthlineBodyPaintTint.w < 0.5 )
			{
				float3 factory = NLWLettering < 1.5 ? float3( 1, 0.515, 0 ) :
					(NLWLettering < 2.5 ? float3( 0.617, 0, 0 ) : float3( 0.863, 0.863, 0.863 ));
				float mask = 1.0 - smoothstep( 0.065, 0.24, distance( paint, factory ) );
				paint = lerp( paint, pigment, mask );
			}
			// Subpixel metal flakes converge to the mean of factory_finish.
			float2 finish = float2( 0.502, 0.0315 );
			[branch] if ( NorthlineDetail < 0.5 ) finish = SampleFactoryFinish( i.RestPosition );
			coatCoverage = (1.0 - max( damage.Primer, damage.Steel )) * (1.0 - damage.Strain * 0.75)
				* (1.0 - max( damage.Abrasion * 0.67, damage.Scratches * 0.44 ));
			coatHeight = (finish.r - 0.5) * 0.008;
			flakes = saturate( (finish.g - 0.015) * 1.3 );
			float3 flakeColor = lerp( paint, float3( 0.67, 0.75, 0.86 ), 0.23 );
			paint = lerp( paint, flakeColor, flakes * coatCoverage * 0.85 );
		}
		float paintMetalness = 0.10 + flakes * coatCoverage * 0.32;
		float paintRoughness = 0.30 - flakes * coatCoverage * 0.07;
		// Uniform per renderer. An unmodified car has no vinyl or badge
	// projections, even when its cavity atlas is present.
	bool decorated = NLWFinish.x > 0.5 || NLWWrap.x > 0.0 || NLWWrap2.x > 0.0 || NLWLivery.x >= 0.5
		|| NLWCutA.x + NLWCutB.x + NLWCutC.x + NLWCutD.x + NLWCutE.x
			+ NLWCutF.x + NLWCutG.x + NLWCutH.x + NLWCutI.x + NLWCutJ.x >= 0.5
		|| NLWMark0.w + NLWMark1.w + NLWMark2.w + NLWMark3.w
			+ NLWMark4.w + NLWMark5.w + NLWMark6.w + NLWMark7.w >= 0.1;
	[branch] if ( decorated && !metalTrim && WeatherBounds.w > 0.5 )
		{
			// x selects the finish. Pearl shifts towards the accent at grazing angles.
			float3 local = float3( i.BodyPosition.y, -i.BodyPosition.x, i.BodyPosition.z );
			float3 q = (local - WeatherOrigin) / max( WeatherBounds.xyz, 1.0 ) - float3( 0.5, 0.5, 0.0 );
			if ( NLWWrap.w < -0.5 ) q.xy = -q.xy;
		float3 fw = abs( ddx(q) ) + abs( ddy(q) );
			if (NLWFinish.x > 0.5)
			{
				paintRoughness = NLWFinish.y;
				paintMetalness = saturate( NLWFinish.z + flakes * NLWFinish.z * 0.18 );
				coatCoverage *= NLWFinish.w;
				if (NLWFinish.x > 4.5)
				{
					float facing = abs( dot( normalize(i.vNormalWs), CalculatePositionToCameraDirWs( m.WorldPosition ) ) );
					paint += pow(1.0-saturate(facing), 2.0) * NLWInkA.rgb * 0.24;
				}
			}
			NorthlineWrap( paint, paintRoughness, paintMetalness, q * WeatherBounds.xyz );
			NorthlineLivery( paint, paintRoughness, paintMetalness, q );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutA, NLWInkA, NLWPlaceA, NLWPrintA );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutB, NLWInkB, NLWPlaceB, NLWPrintB );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutC, NLWInkC, NLWPlaceC, NLWPrintC );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutD, NLWInkD, NLWPlaceD, NLWPrintD );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutE, NLWInkE, NLWPlaceE, NLWPrintE );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutF, NLWInkF, NLWPlaceF, NLWPrintF );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutG, NLWInkG, NLWPlaceG, NLWPrintG );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutH, NLWInkH, NLWPlaceH, NLWPrintH );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutI, NLWInkI, NLWPlaceI, NLWPrintI );
			NorthlineVinyl( paint, paintRoughness, paintMetalness, q, fw, NLWCutJ, NLWInkJ, NLWPlaceJ, NLWPrintJ );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark0, NLWFace0, NLWBadge0 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark1, NLWFace1, NLWBadge1 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark2, NLWFace2, NLWBadge2 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark3, NLWFace3, NLWBadge3 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark4, NLWFace4, NLWBadge4 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark5, NLWFace5, NLWBadge5 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark6, NLWFace6, NLWBadge6 );
			NorthlineBadge( paint, paintRoughness, paintMetalness, i.BodyPosition, NLWMark7, NLWFace7, NLWBadge7 );
		}
		if ( metalTrim )
		{
			ApplyChrome( m, float4( paint, 1.0 ), 1.0 );
			paint = m.Albedo;
			paintMetalness = m.Metalness;
			paintRoughness = m.Roughness;
		}
		float3 primerColor = lerp( float3( 0.20, 0.19, 0.17 ), paint * 0.46, 0.26 );
		float abrasion = saturate( damage.Scratches * 0.59 + damage.Abrasion * 0.39 );
		float3 abradedPaint = lerp( paint, sqrt( saturate( paint ) ), abrasion );
		float3 steelColor = lerp( float3( 0.41, 0.42, 0.43 ), float3( 0.67, 0.68, 0.69 ), max( damage.Scratches, damage.ExposedCrease ) );
		m.Albedo = lerp( lerp( abradedPaint, primerColor, damage.Primer ), steelColor, damage.Steel );
		m.Metalness = lerp( lerp( paintMetalness, 0.0, damage.Primer ), lerp( 0.99, 0.52, damage.ExposedCrease ), damage.Steel );
		m.Roughness = lerp( paintRoughness, 0.35, damage.Strain );
		m.Roughness = lerp( m.Roughness, 0.62, abrasion );
		m.Roughness = lerp( m.Roughness, 0.57, damage.Primer );
		m.Roughness = lerp( m.Roughness, lerp( 0.32, 0.19, damage.Scratches ), damage.Steel );
		m.Albedo *= 1.0 - saturate( damage.FoldShadow ) * 0.43;
		m.AmbientOcclusion = 1.0 - saturate( damage.FoldShadow ) * 0.64;
		float patina = 0.0;
		if ( !metalTrim && (WeatherBounds.w > 0.5 || WeatherFinish.x > 0.0) )
			patina = NorthlinePatina( m, i, damage, coatCoverage );
		MudLayer dirt = BodyMud( i );
		coatCoverage *= 1.0 - dirt.Coverage;
		ApplyMud( m, dirt );
	
		float3 baseNormal = float3( 0.0, 0.0, 1.0 );
		[branch] if ( NorthlineDetail < 1.5 )
		{
			baseNormal = DecodeVehicleNormal( NorthlineSample( g_tNormal, uv ).rgb );
			if ( printed && GrimeNormalIndex > 0.0 )
				baseNormal = DecodeVehicleNormal( NorthlineSample( Bindless::GetTexture2D( (int)GrimeNormalIndex ), uv ).rgb );
		}
		[branch] if ( NorthlineDetail < 0.5 && PaintDamageMapsReady > 0.5 && PaintDentCount > 0.0 )
		{
			float2 coarse = DecodeNormal( CrumpledMetalNormal.Sample( g_sAniso, damage.PatternUv ).rgb ).xy;
			float2 impact = DecodeNormal( CarDamageNormal.Sample( g_sAniso, damage.PatternUv * 1.36 + 0.19 ).rgb ).xy;
			float2 wrinkle = DecodeNormal( MetalWrinkleNormal.Sample( g_sAniso, damage.WrinkleUv ).rgb ).xy;
			float2 dent = DecodeNormal( DentNormal.Sample( g_sBilinearClamp, damage.PatternUv * 0.70 + 0.15 ).rgb ).xy;
			float height = CrumpledMetalHeight.Sample( g_sAniso, damage.PatternUv ).r - 0.5;
			float2 slopes = coarse * 0.22 + impact * 0.14 + wrinkle * 0.33 + dent * 0.14;
			baseNormal = normalize( baseNormal + float3( slopes * damage.MapWeight, 0.0 ) );
			damage.Height += height * damage.MapWeight * 0.57;
		}
		float3 shadedNormal = TransformNormal( baseNormal, i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
		if ( metalTrim )
		{
			float polish = (1.0 - max( damage.Primer, damage.Steel )) * (1.0 - dirt.Coverage);
			shadedNormal = normalize( lerp( shadedNormal, i.vNormalWs, polish * 0.76 ) );
		}
		m.Normal = FoldNormal( i.vPositionWithOffsetWs, shadedNormal, damage.Height + patina * (1.0 - dirt.Coverage) + dirt.Height + flakes * coatCoverage * 0.004 );
	
		#if ( S_MODE_DEPTH == 0 )
		if ( metalTrim )
			SharpenChromeReflection( m, (1.0 - max( damage.Primer, damage.Steel )) * (1.0 - dirt.Coverage) );
		if ( !metalTrim && !ToolsVis::WantsToolsVis() )
		{
			// A smooth dielectric coat reflects the environment independently of the pigmented base.
			float3 coatNormal = FoldNormal( i.vPositionWithOffsetWs, normalize( i.vNormalWs ),
				damage.Height + coatHeight );
			[branch] if ( coatCoverage > 0.001 )
			{
				float3 toEye = CalculatePositionToCameraDirWs( m.WorldPosition );
				float grazing = 1.0 - saturate( dot( coatNormal, toEye ) );
				float fresnel = 0.04 + 0.96 * pow( grazing, 5.0 );
				float coat = fresnel * coatCoverage * 0.25;
				float coatRoughness = lerp( 0.18, 0.31, max( damage.Strain, dirt.Coverage ) );
				m.Albedo *= 1.0 - coat;
				m.Emission += EnvMap::From( m.WorldPosition, i.vPositionSs, coatNormal, coatRoughness.xx )
					* coat * m.AmbientOcclusion;
			}
		}
		#endif
	}
	[branch] if ( NLWScorched > 0.0 )
	{
		float3 p = i.RestPosition;
		float patchiness = Grain( p * 0.058 );
		float flakes = Grain( p * 0.36 );
		float grit = Grain( p * 1.65 );
		float coverage = 1.0;
		[branch] if ( NLWScorched < 1.0 ) coverage = NLWScorchCoverage( i, patchiness, flakes );
		float rust = smoothstep( 0.53, 0.82, patchiness * 0.7 + flakes * 0.3 );
		float ash = smoothstep( 0.55, 0.82, flakes * 0.56 + grit * 0.44 ) * (1.0 - rust);
		float3 soot = float3( 0.012, 0.011, 0.010 ) * (0.52 + patchiness);
		soot = lerp( soot, float3( 0.097, 0.032, 0.012 ), rust * 0.82 );
		soot = lerp( soot, float3( 0.153, 0.143, 0.130 ), ash * 0.38 );
		float3 blistered = FoldNormal( i.vPositionWithOffsetWs, normalize( i.vNormalWs ), (flakes + grit) * 0.035 );
		float embers = 4.0 * coverage * (1.0 - coverage) * smoothstep( 0.55, 0.85, flakes * 0.40 + grit * 0.60 );
		m.Albedo = lerp( m.Albedo, soot, coverage );
		m.Metalness = lerp( m.Metalness, 0.08 + rust * 0.09, coverage );
		m.Roughness = lerp( m.Roughness, 0.76 + grit * 0.21, coverage );
		m.Normal = normalize( lerp( m.Normal, blistered, coverage ) );
		m.Emission = m.Emission * (1.0 - coverage) + float3( 0.46, 0.058, 0.005 ) * embers;
	}
	return ShadingModelStandard::Shade( i, m );
}

#endif // PS
