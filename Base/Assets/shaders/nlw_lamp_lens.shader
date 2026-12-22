// northline_lamp_lens.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Vehicle lamp lenses with layered parallax optics and breakable sides";

#include "sbox/pass.slangh"

Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
#include "sbox/common_features.slangh"

#include "sbox/shared.slangh"
float4 LampForward < Attribute( "LampForward" ); >;
float4 LampLeft < Attribute( "LampLeft" ); >;
float4 LampUp < Attribute( "LampUp" ); >;
float4 FrontLensForward < Attribute( "FrontLensForward" ); >;
float4 FrontLensSection0 < Attribute( "FrontLensSection0" ); >;
float4 FrontLensSection1 < Attribute( "FrontLensSection1" ); >;
float4 FrontLensSection2 < Attribute( "FrontLensSection2" ); >;
float4 FrontLensSection3 < Attribute( "FrontLensSection3" ); >;
float4 FrontLensSection4 < Attribute( "FrontLensSection4" ); >;
float4 FrontLensSection5 < Attribute( "FrontLensSection5" ); >;
float4 FrontLensStyles0 < Attribute( "FrontLensStyles0" ); >;
float4 FrontLensStyles1 < Attribute( "FrontLensStyles1" ); >;
float OpticsSurfaceOffset < Default( 0 ); Range( 0, 0.125 ); >;

struct VertexInput
{
	#include "sbox/common_vertex_input.slangh"
};

struct PixelInput
{
	#include "sbox/common_pixel_input.slangh"
	float3 RestPosition : TEXCOORD8;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"

bool WithinLensSection( float2 position, float4 bounds )
{
	return all( bounds.zw > bounds.xy ) && all( position >= bounds.xy - 0.12 ) && all( position <= bounds.zw + 0.12 );
}

[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o = ProcessVertex( i );
	o.RestPosition = i.vPositionOs;
	[branch] if ( OpticsSurfaceOffset > 0.0 && FrontLensForward.y > FrontLensForward.x )
	{
		float4 position = float4( o.RestPosition, 1 );
		float forward = dot( LampForward, position );
		float2 lens = float2( abs( dot( LampLeft, position ) ), dot( LampUp, position ) );
		if ( forward >= FrontLensForward.x && forward <= FrontLensForward.y
			&& (WithinLensSection( lens, FrontLensSection0 ) || WithinLensSection( lens, FrontLensSection1 ) || WithinLensSection( lens, FrontLensSection2 )
				|| WithinLensSection( lens, FrontLensSection3 ) || WithinLensSection( lens, FrontLensSection4 ) || WithinLensSection( lens, FrontLensSection5 )) )
		{
			// Separate the optical surface from the factory trim where their faces overlap.
			o.vPositionWs += o.vNormalWs * OpticsSurfaceOffset;
			o.vPositionPs = Position3WsToPs( o.vPositionWs );
		}
	}
	return FinalizeVertex( o );
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "sbox/classes/light.slangh"

CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
CreateInputTexture2D( TextureNormal, Linear, 8, "NormalizeNormals", "_normal", "", Default3( 0.5, 0.5, 1 ) );
Texture2D g_tColor < Channel( RGB, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
float NorthlineSurface < Attribute( "NorthlineSurface" ); Default( 1.0 ); >;
Texture2D g_tNormal < Channel( RGB, Box( TextureNormal ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
float4 BrokenLampZones < Attribute( "BrokenLampZones" ); >;
float4 HeadlampEmission < Attribute( "HeadlampEmission" ); >;
float4 HeadlampZone0 < Attribute( "HeadlampZone0" ); >;
float4 HeadlampZone1 < Attribute( "HeadlampZone1" ); >;
float4 HeadlampZone2 < Attribute( "HeadlampZone2" ); >;
float4 HeadlampZone3 < Attribute( "HeadlampZone3" ); >;
float4 FrontSignalForward < Attribute( "FrontSignalForward" ); Default4( 0, 0, 0, 0 ); >;
float4 FrontSignalSection < Attribute( "FrontSignalSection" ); Default4( 0, 0, 0, 0 ); >;
float4 RearLensSection0 < Attribute( "RearLensSection0" ); >;
float4 RearLensSection1 < Attribute( "RearLensSection1" ); >;
float4 RearLensSection2 < Attribute( "RearLensSection2" ); >;
float4 BrakeLensSection0 < Attribute( "BrakeLensSection0" ); >;
float4 BrakeLensSection1 < Attribute( "BrakeLensSection1" ); >;
float4 BrakeLensSection2 < Attribute( "BrakeLensSection2" ); >;
float4 RearLensRotatedRange < Attribute( "RearLensRotatedRange" ); >;
float4 RearLensReversedRange < Attribute( "RearLensReversedRange" ); >;
float RearLensTinted < Attribute( "RearLensTinted" ); >;
float4 SharedRearForward < Attribute( "SharedRearForward" ); >;
float4 SharedRearSection < Attribute( "SharedRearSection" ); >;
float4 SharedFrontSignalRange < Attribute( "SharedFrontSignalRange" ); >;
float RearLampLevel < Attribute( "RearLampLevel" ); >;
float4 NLWTailColor < Attribute( "NLWTailColor" ); Default4( 0, 0, 0, 0 ); >;
float BrakeLampLevel < Attribute( "BrakeLampLevel" ); >;
float ReverseLampLevel < Attribute( "ReverseLampLevel" ); >;
float4 ReverseLensForward < Attribute( "ReverseLensForward" ); >;
float4 ReverseLensSplitForward < Attribute( "ReverseLensSplitForward" ); >;
float4 ReverseLensSection0 < Attribute( "ReverseLensSection0" ); >;
float4 ReverseLensSection1 < Attribute( "ReverseLensSection1" ); >;
float4 ReverseLensSection2 < Attribute( "ReverseLensSection2" ); >;
float4 ReverseLensSection3 < Attribute( "ReverseLensSection3" ); >;
float SharedTrim < Default( 0 ); >;
float LampEmission < Default( 0 ); >;
float NLWSealedBeam < Default( 0 ); >;
float HasNormal < Default( 0 ); >;
float OpticsMaterial < Default( 0 ); >;
RenderState( CullMode, NONE );

float HeadlampCoverage( float3 position, float4 zone )
{
	float3 delta = (position - zone.xyz) / float3( 22.0, 15.0, 9.0 );
	return (1.0 - smoothstep( 0.5, 1.0, dot( delta, delta ) )) * zone.w;
}

// X is the clear shell's height, Y its interior depth and Z the emitter's coverage.
float3 LensSection( float2 position, float4 bounds )
{
	float2 radius = (bounds.zw - bounds.xy) * 0.5;
	float2 delta = abs( position - (bounds.xy + radius) ) / max( radius, 0.05 );
	float edge = max( delta.x, delta.y );
	float aspect = max( radius.x, radius.y ) / max( min( radius.x, radius.y ), 0.05 );
	float dome = saturate( 1.0 - lerp( dot( delta, delta ), edge * edge, smoothstep( 1.15, 2.4, aspect ) ) );
	float height = min( min( radius.x, radius.y ) * 0.30, 0.85 ) * dome * dome;
	float cover = (1.0 - smoothstep( 1.02, 1.13, edge )) * step( 0.05, min( radius.x, radius.y ) );
	return float3( height, dome, cover );
}

float RedLensMask( float3 color )
{
	float red = color.r - max( color.g, color.b );
	float purity = red / max( color.r, 0.002 );
	return smoothstep( 0.0015, 0.022, red ) * smoothstep( 0.48, 0.82, purity );
}

// Values from NorthlineCarLights.FrontLensStyle. Each insert has its own optical surface and emitter.
#define FRONT_RECT_REFLECTOR 1
#define FRONT_ROUND_REFLECTOR 2
#define FRONT_CLEAR_REFLECTOR 3
#define FRONT_CLEAR_ROUND 4
#define FRONT_PROJECTOR 5
#define FRONT_LED_PROJECTOR 6
#define FRONT_HALO_PROJECTOR 7
#define FRONT_LED_STRIP 8
#define FRONT_ATLAS_LED 9
#define FRONT_LED_ARRAY 10
#define FRONT_RECT_PROJECTOR 11
#define FRONT_LED_FRAME 12
#define FRONT_DIFFUSER 13
#define FRONT_TWIN_REFLECTOR 14
#define FRONT_FACTORY_MARKER 15

float OpticsSectionDistance( float2 position, float4 bounds )
{
	float2 size = bounds.zw - bounds.xy;
	float2 edge = abs( (position - bounds.xy) / max( size, 0.05 ) * 2.0 - 1.0 );
	return max( edge.x, edge.y ) + (min( size.x, size.y ) <= 0.05 ? 100.0 : 0.0);
}

void ConsiderFrontLens( float2 position, float4 candidate, float style, inout float4 bounds, inout int selected, inout float score )
{
	float distance = OpticsSectionDistance( position, candidate );
	if ( distance > 1.04 ) return;
	// A separate insert takes precedence over a strip that wraps around it.
	float priority = style == FRONT_ATLAS_LED || style == FRONT_LED_STRIP ? 2.0 : 0.0;
	if ( distance + priority >= score ) return;
	score = distance + priority;
	bounds = candidate;
	selected = (int)style;
}

bool SelectFrontLens( float2 position, out float4 bounds, out int style )
{
	bounds = FrontLensSection0;
	style = 0;
	float score = 10.0;
	ConsiderFrontLens( position, FrontLensSection0, FrontLensStyles0.x, bounds, style, score );
	ConsiderFrontLens( position, FrontLensSection1, FrontLensStyles0.y, bounds, style, score );
	ConsiderFrontLens( position, FrontLensSection2, FrontLensStyles0.z, bounds, style, score );
	ConsiderFrontLens( position, FrontLensSection3, FrontLensStyles0.w, bounds, style, score );
	ConsiderFrontLens( position, FrontLensSection4, FrontLensStyles1.x, bounds, style, score );
	ConsiderFrontLens( position, FrontLensSection5, FrontLensStyles1.y, bounds, style, score );
	return score < 10.0;
}

float3 LensSurfaceGradient( float height, float3 gradientX, float3 gradientY )
{
	return ddx( height ) * gradientX + ddy( height ) * gradientY;
}

float3 LensShellNormal( float3 normal, float3 baseNormal, float height, float3 dpdx, float3 dpdy,
	out float3 gradientX, out float3 gradientY )
{
	float3 alongX = cross( dpdy, normal );
	float3 alongY = cross( normal, dpdx );
	float det = dot( dpdx, alongX );
	float inverseDet = sign( det ) / max( abs( det ), 1e-8 );
	gradientX = alongX * inverseDet;
	gradientY = alongY * inverseDet;
	return normalize( lerp( normal, normalize( baseNormal ), 0.35 ) - LensSurfaceGradient( height, gradientX, gradientY ) );
}

#if ( !S_MODE_DEPTH )
float LensFlutes( float phase )
{
	const float tau = 6.2831853;
	float detail = 1.0 - smoothstep( 0.15, 0.55, fwidth( phase ) );
	return 0.5 + 0.5 * cos( phase * tau ) * detail;
}

float ReflectorDepth( float2 p, float rectangular )
{
	float edge = max( abs( p.x ), abs( p.y ) );
	float shape = lerp( dot( p, p ), edge * edge, rectangular );
	return saturate( 1.0 - shape ) * 0.92 + 0.08;
}

float TraceReflector( float2 origin, float2 ray, float rectangular )
{
	// Find the first hit on the curved reflector, in units of chamber depth.
	float2 limits = float2( 0.0, 1.0 );
	[unroll]
	for ( int stepIndex = 0; stepIndex < 5; ++stepIndex )
	{
		float stepDepth = (limits.x + limits.y) * 0.5;
		float surface = ReflectorDepth( origin + ray * stepDepth, rectangular );
		limits = stepDepth < surface ? float2( stepDepth, limits.y ) : float2( limits.x, stepDepth );
	}
	float before = ReflectorDepth( origin + ray * limits.x, rectangular ) - limits.x;
	float after = limits.y - ReflectorDepth( origin + ray * limits.y, rectangular );
	return lerp( limits.x, limits.y, saturate( before / max( before + after, 1e-4 ) ) );
}

float LensInteriorVisibility( float3 color )
{
	return smoothstep( 0.0012, 0.012, max( color.r, max( color.g, color.b ) ) );
}

struct LensReflection
{
	bool Enabled;
	float3 Surface;
	float3 MirrorNormal;
	float3 MirrorTint;
	float3 SecondaryTint;
};

float3 ReflectorLighting( Material m, LensReflection optics, float3 receiverNormal )
{
	float3 view = CalculatePositionToCameraDirWs( m.WorldPosition );
	float3 reflected = 0.0;
	const uint lightCount = Light::Count( m.ScreenPosition );
	[loop]
	for ( uint li = 0; li < lightCount; ++li )
	{
		Light light = Light::From( m.WorldPosition, m.ScreenPosition, li, m.LightmapUV, receiverNormal );
		float incidence = dot( optics.Surface, light.Direction );
		float alignment = smoothstep( 0.975, 0.9995, dot( view, light.Direction ) );
		float glint = pow( saturate( dot( view, reflect( -light.Direction, optics.MirrorNormal ) ) ), 18.0 );
		float3 returnColor = (optics.MirrorTint * glint + optics.SecondaryTint * (alignment * alignment)) * saturate( incidence );
		reflected += returnColor * light.Color * (light.Attenuation * light.Visibility);
	}
	return reflected;
}

void ShadeLens( inout Material m, inout LensReflection optics, float2 position, float2 uv,
	float3 geometricNormal, float3 dpdx, float3 dpdy, float2 dudx, float2 dudy, float2 dsdx, float2 dsdy,
	float4 bounds, float3 profile, bool headlamp, int style, bool amber, float signal )
{
	float3 view = CalculatePositionToCameraDirWs( m.WorldPosition );
	float3 gradientX, gradientY;
	float3 shellNormal = LensShellNormal( geometricNormal, m.Normal, profile.x, dpdx, dpdy, gradientX, gradientY );
	float facing = saturate( dot( shellNormal, view ) );
	float2 radius = max( (bounds.zw - bounds.xy) * 0.5, 0.05 );
	float aspect = max( radius.x, radius.y ) / min( radius.x, radius.y );
	float rectangular = smoothstep( 1.15, 2.4, aspect );
	float2 chamber = (position - (bounds.xy + radius)) / radius;
	float hasChamber = saturate( profile.z * 4.0 );
	float pixelsPerInch = max( length( dpdx ), length( dpdy ) );
	float parallaxLod = 1.0 - smoothstep( 0.21, 0.80, pixelsPerInch );
	float depth = lerp( 1.25, clamp( min( radius.x, radius.y ) * 0.88, 0.55, 3.2 ), hasChamber );

	// Refract at the shell, then intersect the recessed bowl. The diffuser is closer to the shell.
	float3 refracted = refract( -view, shellNormal, 1.0 / 1.49 );
	float rayDepth = max( -dot( refracted, geometricNormal ), 0.28 );
	float2 screenRay = float2( dot( refracted, gradientX ), dot( refracted, gradientY ) ) * (depth * parallaxLod / rayDepth);
	float2 uvRay = dudx * screenRay.x + dudy * screenRay.y;
	float2 surfaceRay = dsdx * screenRay.x + dsdy * screenRay.y;
	float rayLimit = min( 1.0, 0.085 / max( length( uvRay ), 1e-4 ) );
	surfaceRay *= rayLimit;
	uvRay *= rayLimit;
	float hitDepth = 0.75;
	[branch]
	if ( hasChamber > 0.0 && parallaxLod > 0.0 )
		hitDepth = lerp( hitDepth, TraceReflector( chamber, surfaceRay / radius, rectangular ), hasChamber );

	float2 bowlPosition = position + surfaceRay * hitDepth;
	float2 diffuserPosition = position + surfaceRay * min( hitDepth, 0.24 );
	float3 shellColor = m.Albedo;
	float3 backing = g_tColor.SampleGrad( g_sAniso, uv + uvRay * hitDepth, dudx, dudy ).rgb;
	float red = RedLensMask( shellColor );
	float coverage = LensInteriorVisibility( shellColor );
	// Keep the atlas' housing and color dividers at the surface, even where an offset crosses into another cell.
	float3 shellHue = NormalizeSafe( shellColor );
	float3 backingHue = NormalizeSafe( backing );
	float sameSection = smoothstep( 0.90, 0.994, dot( shellHue, backingHue ) ) * LensInteriorVisibility( backing );
	float3 inner = lerp( shellColor, backing, 0.64 * coverage * sameSection );

	float bowlRadius = length( chamber + surfaceRay * hitDepth / radius );
	float diffuserRadius = length( chamber + surfaceRay * min( hitDepth, 0.24 ) / radius );
	float roundLens = (1.0 - rectangular) * smoothstep( 0.0, 0.24, profile.y );

	// Round bowls use concentric Fresnel steps; strip lenses use straight pressed flutes.
	float horizontalFlutes = LensFlutes( diffuserPosition.y * 3.2 );
	float verticalFlutes = LensFlutes( diffuserPosition.x * 4.1 );
	float circularFlutes = LensFlutes( diffuserRadius * 8.0 );
	float grooves = lerp( horizontalFlutes * (0.50 + 0.50 * verticalFlutes), circularFlutes, roundLens );
	float lip = 1.0 - smoothstep( 0.015, 0.095, abs( bowlRadius - 0.76 ) );
	float bowlHeight = (-depth * hitDepth * 0.44 + 0.018 * grooves) * smoothstep( 0.0, 0.22, profile.y );
	float3 bowl = normalize( geometricNormal - LensSurfaceGradient( bowlHeight, gradientX, gradientY ) );

	// Staggered prism cells in the backing return light toward its source.
	float2 cells = bowlPosition * 4.0;
	cells.x += floor( cells.y ) * 0.5;
	float2 cell = abs( frac( cells ) - 0.5 );
	float facets = 1.0 - smoothstep( 0.24, 0.47, max( cell.x + cell.y * 0.45, cell.y ) );
	float resolved = 1.0 - smoothstep( 0.22, 0.64, max( fwidth( bowlPosition.x ), fwidth( bowlPosition.y ) ) * 4.0 );
	facets = lerp( 0.55, facets, resolved );
	float fresnel = 0.039 + 0.961 * pow( 1.0 - facing, 5.0 );
	float edgeTint = lerp( 0.77, 1.04, smoothstep( 0.0, 0.32, profile.y ) );
	float transmission = (1.0 - fresnel) * lerp( 1.0, edgeTint, profile.z );
	float cavityShade = lerp( 0.64, 1.0, smoothstep( 0.08, 0.53, hitDepth ) );
	float diffuser = lerp( 1.0, cavityShade * (0.82 + 0.34 * grooves + 0.20 * lip * roundLens)
		* lerp( 1.0, 0.80 + 0.40 * facets, red ), coverage );
	m.Albedo = inner * transmission * diffuser;
	m.Normal = shellNormal;
	m.Roughness = lerp( 0.23, 0.11, max( red, profile.z ) );

	// The textured optical inserts modulate the switched emitter.
	float3 verticalAxis = NormalizeSafe( dsdx.y * gradientX + dsdy.y * gradientY );
	float spread = 1.0 - lerp( 0.27, 0.14, roundLens ) * pow( abs( dot( view, verticalAxis ) ), 1.5 );
	if ( headlamp )
	{
		// The native atlas defines the filament, LEDs and dividers. Only the light level
		// changes with the beam switch. Never paint a substitute lens over these UVs.
		float brightest = max( shellColor.r, max( shellColor.g, shellColor.b ) );
		float darkest = min( shellColor.r, min( shellColor.g, shellColor.b ) );
		float chroma = (brightest - darkest) / max( brightest, 0.002 );
		float warmTrim = smoothstep( 0.30, 0.70, chroma ) * smoothstep( 0.005, 0.035, shellColor.r - shellColor.b );
		float lamp = profile.z * coverage * spread * diffuser;
		float3 indicator = shellColor * (signal * warmTrim);
		if ( amber )
		{
			m.Emission = indicator * (2.15 * lamp);
		}
		else
		{
			float neutral = 1.0 - smoothstep( 0.35, 0.82, chroma );
			float3 source = lerp( 0.30, 1.0, sqrt( saturate( inner ) ) );
			float gain = 0.39;
			if ( style == FRONT_ATLAS_LED || style == FRONT_LED_ARRAY || style == FRONT_LED_FRAME )
				gain = 0.47 * smoothstep( 0.036, 0.25, brightest );
			if ( style == FRONT_FACTORY_MARKER )
			{
				source = inner;
				neutral = 1.0;
				gain = 0.24;
			}
			if ( NLWSealedBeam > 0.5 )
			{
				source = lerp( shellColor, inner, 0.32 ) + 0.32 * exp2( -14.0 * bowlRadius * bowlRadius );
				float high = step( 1.5, HeadlampEmission.w );
				gain = NLWSealedBeam > 1.5 ? 0.36 * high : lerp( 0.43, 0.26, high );
			}
			m.Emission = HeadlampEmission.rgb * source * (lamp * neutral * gain) + indicator * 1.2;
		}
	}
	else if ( RearLampLevel > 0.0 || BrakeLampLevel > 0.0 )
	{
		// Some models place an unlit cover over the switched mesh. Illuminate the red plastic in the lamp sections too.
		float configured = step( 0.05, RearLensSection0.z - RearLensSection0.x );
		float purity = (shellColor.r - max( shellColor.g, shellColor.b )) / max( shellColor.r, 0.001 );
		float redPlastic = smoothstep( 0.001, 0.009, shellColor.r ) * smoothstep( 0.42, 0.76, purity );
		float3 lit = max( inner, (0.28 + 0.65 * sqrt( saturate( inner.r ) )) * float3( 1.0, 0.035, 0.012 ) );
		float brakeCoverage = 0.0;
		[branch] if ( BrakeLensSection0.z > BrakeLensSection0.x )
			brakeCoverage = max( LensSection( position, BrakeLensSection0 ).z,
				max( LensSection( position, BrakeLensSection1 ).z, LensSection( position, BrakeLensSection2 ).z ) );
		float level = lerp( RearLampLevel, BrakeLampLevel, brakeCoverage );
		float sourceBrightness = max( shellColor.r, max( shellColor.g, shellColor.b ) );
		float tintedCover = RearLensTinted * (1.0 - smoothstep( 0.03, 0.14, sourceBrightness )) * lerp( 0.55, 0.85, profile.y );
		float section = max( profile.z, brakeCoverage );
		float emitter = max( max( red, redPlastic ), tintedCover ) * lerp( step( 0.01, LampEmission ), section, configured );
		m.Emission = max( m.Emission, lit * (level * spread * diffuser * emitter) );
	}
	if ( facing > 0.05 && max( inner.r, max( inner.g, inner.b ) ) > 0.002 )
	{
		float3 filter = sqrt( saturate( inner ) ) * transmission;
		optics.Enabled = true;
		optics.Surface = geometricNormal;
		optics.MirrorNormal = bowl;
		optics.MirrorTint = filter * ((headlamp ? 0.32 : 0.16) + 0.45 * grooves + 0.22 * lip * roundLens);
		optics.SecondaryTint = headlamp ? 0.0 : filter * red * (0.23 + 0.68 * facets);
	}
}
#endif

bool WithinBrokenLens( float2 p, float4 rect )
{
    return all( rect.zw > rect.xy ) && all( p >= rect.xy - 0.22 ) && all( p <= rect.zw + 0.22 );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float4 position = float4( i.RestPosition, 1.0 );
	float forward = dot( LampForward, position );
	float across = dot( LampLeft, position );
	float up = dot( LampUp, position );
	if ( RearLensRotatedRange.y > RearLensRotatedRange.x && up >= RearLensRotatedRange.x && up <= RearLensRotatedRange.y )
	{
		float restForward = forward;
		forward = up;
		up = -restForward;
	}
	if ( RearLensReversedRange.y > RearLensReversedRange.x && forward >= RearLensReversedRange.x && forward <= RearLensReversedRange.y )
	{
		forward = -forward;
		across = -across;
	}
	float2 lensPosition = float2( abs( across ), up );
	float2 uv = i.vTextureCoords.xy;
	// Compute screen derivatives before section tests and damage clipping, then use explicit texture gradients.
	float3 dpdx = ddx( i.vPositionWithOffsetWs );
	float3 dpdy = ddy( i.vPositionWithOffsetWs );
	#if ( !S_MODE_DEPTH )
	float2 dsdx = ddx( lensPosition );
	float2 dsdy = ddy( lensPosition );
	#endif
	float2 duvdx = ddx( uv );
	float2 duvdy = ddy( uv );
	bool configured = FrontLensForward.y > FrontLensForward.x;
	bool headlamp = false;
	float4 frontBounds = FrontLensSection0;
	int frontStyle = 0;
	bool amber = OpticsMaterial > 0.5 && FrontSignalForward.y > FrontSignalForward.x
		&& forward >= FrontSignalForward.x && forward <= FrontSignalForward.y
		&& OpticsSectionDistance( lensPosition, FrontSignalSection ) < 1.016;
	if ( amber )
	{
		frontBounds = FrontSignalSection;
		headlamp = true;
	}
	else if ( OpticsMaterial > 0.5 && configured && forward >= FrontLensForward.x && forward <= FrontLensForward.y )
		headlamp = SelectFrontLens( lensPosition, frontBounds, frontStyle );
	float reverseCoverage = 0.0;
	if ( ReverseLensForward.y > ReverseLensForward.x && forward >= ReverseLensForward.x && forward <= ReverseLensForward.y )
	{
		float first = OpticsSectionDistance( lensPosition, ReverseLensSection0 );
		float second = OpticsSectionDistance( lensPosition, ReverseLensSection1 );
		if ( ReverseLensSplitForward.y > ReverseLensSplitForward.x )
		{
			if ( forward < ReverseLensSplitForward.x || forward > ReverseLensSplitForward.y ) first = 100.0;
			if ( forward < ReverseLensSplitForward.z || forward > ReverseLensSplitForward.w ) second = 100.0;
		}
		float reverseDistance = min( min( first, second ),
			min( OpticsSectionDistance( lensPosition, ReverseLensSection2 ), OpticsSectionDistance( lensPosition, ReverseLensSection3 ) ) );
		reverseCoverage = 1.0 - smoothstep( 0.93, 1.05, reverseDistance );
	}
	bool sharedTrim = SharedTrim > 0.5;
	bool rearLamp = !headlamp && forward < 0.0 && (!sharedTrim || reverseCoverage > 0.0 || (forward >= SharedRearForward.x && forward <= SharedRearForward.y
		&& all( lensPosition >= SharedRearSection.xy ) && all( lensPosition <= SharedRearSection.zw )));
	bool sharedSignal = sharedTrim && forward >= SharedFrontSignalRange.x && forward <= SharedFrontSignalRange.y
		&& up >= SharedFrontSignalRange.z && up <= SharedFrontSignalRange.w
		&& lensPosition.x >= SharedRearSection.x && lensPosition.x <= SharedRearSection.z;
	float lampSide = headlamp ? across * FrontLensForward.z : across;
	float broken = headlamp || forward > 0.0
		? (lampSide >= 0.0 ? BrokenLampZones.x : BrokenLampZones.y)
		: (lampSide >= 0.0 ? BrokenLampZones.z : BrokenLampZones.w);
	if ( sharedTrim && !headlamp && !rearLamp && !sharedSignal ) broken = 0.0;
	
    [branch] if ( broken > 0.5 )
    {
        bool tailSection = rearLamp && (
            WithinBrokenLens( lensPosition, RearLensSection0 ) ||
            WithinBrokenLens( lensPosition, RearLensSection1 ) ||
            WithinBrokenLens( lensPosition, RearLensSection2 ) ||
            WithinBrokenLens( lensPosition, BrakeLensSection0 ) ||
            WithinBrokenLens( lensPosition, BrakeLensSection1 ) ||
            WithinBrokenLens( lensPosition, BrakeLensSection2 ));
        bool optical = headlamp || sharedSignal || reverseCoverage > 0.0 || tailSection;
        if ( optical ) discard;
    }

	Material m = Material::Init( i );
	m.Roughness = sharedTrim ? 0.38 : 0.24;
	if ( HasNormal > 0.5 )
	{
		float3 packedNormal = g_tNormal.SampleGrad( g_sAniso, uv, duvdx, duvdy ).rgb;
		float3 normal = NorthlineSurface > 0.5 ? DecodeHemiOctahedronNormal( packedNormal.rg ) : DecodeNormal( packedNormal );
		m.Normal = TransformNormal( normal, i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
	}
	// Use the very same shell and reflector in the depth and colour passes.
	// SelectFrontLens has already resolved overlaps across all six front sections.
	float4 bounds = frontBounds;
	float3 profile = 0.0;
	if ( headlamp )
	{
		if ( frontStyle == FRONT_TWIN_REFLECTOR )
		{
			float divider = (bounds.x + bounds.z) * 0.5;
			if ( lensPosition.x < divider ) bounds.z = divider;
			else bounds.x = divider;
		}
		profile = LensSection( lensPosition, bounds );
	}
	else if ( rearLamp )
	{
		float3 section0 = LensSection( lensPosition, RearLensSection0 );
		float3 section1 = LensSection( lensPosition, RearLensSection1 );
		float3 section2 = LensSection( lensPosition, RearLensSection2 );
		profile = max( section0, max( section1, section2 ) );
		bounds = section0.y >= section1.y ? RearLensSection0 : RearLensSection1;
		if ( section2.y > max( section0.y, section1.y ) ) bounds = RearLensSection2;
	}
	#if ( S_MODE_DEPTH )
	if ( headlamp || rearLamp )
	{
		float3 gradientX, gradientY;
		m.Normal = LensShellNormal( normalize( i.vNormalWs ), m.Normal, profile.x, dpdx, dpdy, gradientX, gradientY );
		float red = RedLensMask( g_tColor.SampleGrad( g_sAniso, uv, duvdx, duvdy ).rgb );
		m.Roughness = lerp( 0.23, 0.11, max( red, profile.z ) );
	}
	return DepthNormals::Output( m.Normal, m.Roughness, m.Opacity );
	#else
	m.Albedo = g_tColor.SampleGrad( g_sAniso, uv, duvdx, duvdy ).rgb;
	float signal = lampSide >= 0.0 ? FrontSignalForward.z : FrontSignalForward.w;
	m.Emission = headlamp || (sharedTrim && !rearLamp && !sharedSignal) ? 0.0 : m.Albedo * (sharedSignal ? 1.2 * signal : LampEmission);
	LensReflection optics = (LensReflection)0;
	if ( headlamp || rearLamp )
		ShadeLens( m, optics, lensPosition, uv, normalize( i.vNormalWs ), dpdx, dpdy, duvdx, duvdy, dsdx, dsdy,
			bounds, profile, headlamp, frontStyle, amber, signal );
	else if ( !configured && forward > 0.0 )
	{
		float3 vehiclePosition = float3( forward, across, up );
		float coverage = max( max( HeadlampCoverage( vehiclePosition, HeadlampZone0 ), HeadlampCoverage( vehiclePosition, HeadlampZone1 ) ),
			max( HeadlampCoverage( vehiclePosition, HeadlampZone2 ), HeadlampCoverage( vehiclePosition, HeadlampZone3 ) ) );
		m.Emission += HeadlampEmission.rgb * coverage * lerp( 0.3, 1.0, m.Albedo );
	}
	// Reuse the clustered light and shadow traversal for every type of lens.
	if ( rearLamp && !sharedSignal && NLWTailColor.w > 0.0 )
	{
		float bright = max( m.Emission.r, max( m.Emission.g, m.Emission.b ) );
		m.Emission = lerp( m.Emission, NLWTailColor.rgb * bright, NLWTailColor.w );
	}
	[branch] if ( optics.Enabled )
		m.Emission += ReflectorLighting( m, optics, NormalizeSafe( cross( dpdy, dpdx ) ) );
	if ( reverseCoverage > 0.0 && ReverseLampLevel > 0.0 )
	{
		float lightness = max( m.Albedo.r, max( m.Albedo.g, m.Albedo.b ) );
		float glass = 0.43 + 0.45 * sqrt( saturate( lightness ) );
		float3 reversing = float3( 1.0, 0.96, 0.89 ) * (ReverseLampLevel * glass);
		m.Emission = lerp( m.Emission, reversing, reverseCoverage );
	}
	if ( broken > 0.5 ) m.Emission = 0.0;
	return ShadingModelStandard::Shade( i, m );
	#endif
}

#endif // PS

