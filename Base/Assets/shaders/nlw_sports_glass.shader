// northline_sports_glass.shader: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).
// HEADER: Description = "Automotive glass with refractive tempered-glass fractures";

#include "sbox/pass.slangh"

Mode( Forward );

#define CUSTOM_MATERIAL_INPUTS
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
	float2 GlassPane : TEXCOORD8;
	float2 GlassFinishUv : TEXCOORD9;
	float3 GlassMudPosition : TEXCOORD10;
	nointerpolation float4 CabinOrigin : TEXCOORD12;
	nointerpolation float3 CabinForward : TEXCOORD13;
	nointerpolation float3 CabinLeft : TEXCOORD14;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"
float4 GlassCabinCenter < Attribute( "GlassCabinCenter" ); Default4( 0, 0, 0, 0 ); >;
float3 GlassCabinForward < Attribute( "GlassCabinForward" ); Default3( 1, 0, 0 ); >;
float3 GlassCabinLeft < Attribute( "GlassCabinLeft" ); Default3( 0, 1, 0 ); >;
float4 GlassAcross < Attribute( "GlassAcross" ); Default4( 0.0, 1.0, 0.0, 0.0 ); >;
float4 SoilBasisX < Attribute( "SoilBasisX" ); Default4( 1, 0, 0, 0 ); >;
float4 SoilBasisY < Attribute( "SoilBasisY" ); Default4( 0, 1, 0, 0 ); >;
float4 SoilBasisZ < Attribute( "SoilBasisZ" ); Default4( 0, 0, 1, 0 ); >;

[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
	PixelInput o = ProcessVertex( i );
	o.NorthlineCut = NorthlineOpening( o.vPositionWs );
	if ( GlassCabinCenter.w > 1.5 )
	{
	    // The instance matrix starts in mesh bind space. Undo the same rigid
	    // projection used for GlassMudPosition before transforming the cabin.
	    float3 offset = GlassCabinCenter.xyz - float3( SoilBasisX.w, SoilBasisY.w, SoilBasisZ.w );
	    float3 bindCenter = offset.x * SoilBasisX.xyz + offset.y * SoilBasisY.xyz + offset.z * SoilBasisZ.xyz;
	    float3x4 frame = GetTransformMatrix( i.nInstanceTransformID );
	    o.CabinOrigin = float4( mul( frame, float4( bindCenter, 1 ) ), 1 );
	    o.CabinForward = normalize( mul( frame, float4( SoilBasisX.xyz, 0 ) ) );
	    o.CabinLeft = normalize( mul( frame, float4( SoilBasisY.xyz, 0 ) ) );
	}
	else
	{
	    o.CabinOrigin = GlassCabinCenter;
	    o.CabinForward = GlassCabinForward;
	    o.CabinLeft = GlassCabinLeft;
	}
	float3 normal;
	float4 tangent;
	VS_DecodeObjectSpaceNormalAndTangent( i, normal, tangent );
	o.GlassPane = float2( dot( i.vPositionOs, GlassAcross.xyz ) + GlassAcross.w, abs( dot( normal, GlassAcross.xyz ) ) );
	float along = dot( i.vPositionOs, cross( GlassAcross.xyz, float3( 0.0, 0.0, 1.0 ) ) );
	float sideways = smoothstep( 0.55, 0.85, o.GlassPane.y );
	o.GlassFinishUv = float2( lerp( o.GlassPane.x, along, sideways ), i.vPositionOs.z ) / 34.0;
	float4 rest = float4( i.vPositionOs, 1.0 );
	o.GlassMudPosition = float3( dot( rest, SoilBasisX ), dot( rest, SoilBasisY ), dot( rest, SoilBasisZ ) );
	return FinalizeVertex( o );
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/classes/screen_space_trace.slangh"
#include "nlw_detail.slangh"

BoolAttribute( translucent, true );
BoolAttribute( bWantsFBCopyTexture, true );
RenderState( DepthEnable, true );
RenderState( DepthFunc, GREATER_EQUAL );
RenderState( DepthWriteEnable, false );
RenderState( CullMode, NONE );
RenderState( BlendEnable, true );
RenderState( SrcBlend, ONE );
RenderState( DstBlend, INV_SRC_ALPHA );
RenderState( SrcBlendAlpha, ONE );
RenderState( DstBlendAlpha, INV_SRC_ALPHA );

CreateInputTexture2D( GlassFinish, Linear, 8, "", "_finish", "Glass", Default3( 0.5, 0.0, 0.0 ) );
Texture2D GlassFinishMap < Channel( RGB, Box( GlassFinish ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
CreateInputTexture2D( RoadMud, Linear, 8, "", "_mud", "Mud", Default3( 0.0, 0.5, 0.0 ) );
Texture2D RoadMudMap < Channel( RGB, Box( RoadMud ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D SceneColorCopy < Attribute( "FrameBufferCopyTexture" ); SrgbRead( false ); >;
float4 FrameBufferCopyRectangle < Attribute( "FrameBufferCopyRectangle" ); Default4( 0.0, 0.0, 1.0, 1.0 ); >;
float NorthlineSurface < Attribute( "NorthlineSurface" ); Default( 1.0 ); >;
float NorthlineHoodFinish < Attribute( "NorthlineHoodFinish" ); Default( 0.0 ); >;
float NorthlineHoodShattered < Attribute( "NorthlineHoodShattered" ); Default( 0.0 ); >;
float GlassSoiling < Default( 0.35 ); Range( 0.0, 1.0 ); UiGroup( "Glass" ); >;
float GlassRefraction < Default( 1.0 ); Range( 0.0, 2.0 ); UiGroup( "Glass" ); >;
float4 WindowTint < Attribute( "WindowTint" ); Default4( 0, 0, 0, 0 ); >;
float4 SoilWheel0 < Attribute( "SoilWheel0" ); Default4( 0, 0, 0, 0 ); >;
float4 SoilWheel2 < Attribute( "SoilWheel2" ); Default4( 0, 0, 0, 0 ); >;
// One dynamic 6x1 RGBA16F texture per dirty vehicle. Slots 1..4 select a
// wheel, 5 is the body or a window, 0 uses no texture (e.g. detached wheels).
Texture2D NLWSoilMap < Attribute( "NLWSoilMap" ); SrgbRead( false ); >;
float NLWSoilSlot < Attribute( "NLWSoilSlot" ); Default( 0 ); >;

float SoilGlassBelt < Attribute( "SoilGlassBelt" ); Default( 0 ); >;
float MudSeed < Attribute( "MudSeed" ); Default( 0 ); >;
// Some lamp bodygroups share the cabin's glass material. Test their covers
// in the undeformed pose so the broken side stays gone after a crush or a light switch.
float4 BrokenLampZones < Attribute( "BrokenLampZones" ); Default4( 0, 0, 0, 0 ); >;
float3 FrontCoverCenter < Attribute( "FrontCoverCenter" ); Default3( 0, 0, 0 ); >;
float3 FrontCoverHalf < Attribute( "FrontCoverHalf" ); Default3( 0, 0, 0 ); >;
float3 RearCoverCenter < Attribute( "RearCoverCenter" ); Default3( 0, 0, 0 ); >;
float3 RearCoverHalf < Attribute( "RearCoverHalf" ); Default3( 0, 0, 0 ); >;
float3 GlassRestOrigin < Attribute( "GlassRestOrigin" ); Default3( 0, 0, 0 ); >;
float3 GlassRestScale < Attribute( "GlassRestScale" ); Default3( 1, 1, 1 ); >;
float4 BrokenGlassZones < Attribute( "BrokenGlassZones" ); Default4( 0.0, 0.0, 0.0, 0.0 ); >;
float WindowDamageCount < Attribute( "WindowDamageCount" ); Default( 0 ); >;
float4 WholePaneImpact < Attribute( "WholePaneImpact" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot0 < Attribute( "NLWSlot0" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot1 < Attribute( "NLWSlot1" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot2 < Attribute( "NLWSlot2" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot3 < Attribute( "NLWSlot3" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot4 < Attribute( "NLWSlot4" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot5 < Attribute( "NLWSlot5" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot6 < Attribute( "NLWSlot6" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot7 < Attribute( "NLWSlot7" ); Default4( 0, 0, 0, 0 ); >;
float4 NLWSlot8 < Attribute( "NLWSlot8" ); Default4( 0, 0, 0, 0 ); >;
float NLWVisor < Attribute( "NLWVisor" ); Default( 0 ); >;
// Armored panes with a slot set on this renderer. NLWExtraPanes is bound when it is above nine.
float NLWArmorPanes < Attribute( "NLWArmorPanes" ); Default( 0 ); >;
float4 WindowImpact0 < Attribute( "WindowImpact0" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact1 < Attribute( "WindowImpact1" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact2 < Attribute( "WindowImpact2" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact3 < Attribute( "WindowImpact3" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact4 < Attribute( "WindowImpact4" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact5 < Attribute( "WindowImpact5" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact6 < Attribute( "WindowImpact6" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact7 < Attribute( "WindowImpact7" ); Default4( 0, 0, 0, 0 ); >;
float4 WindowImpact8 < Attribute( "WindowImpact8" ); Default4( 0, 0, 0, 0 ); >;
// Windows ten and up: 55 impacts followed by 55 armor slots.
StructuredBuffer<float4> NLWExtraPanes < Attribute( "NLWExtraPanes" ); >;
// Ids 10-13 are the lamp covers, so the tenth window onwards starts at id 14.
int PaneSlot( int pane ) { return pane <= 9 ? pane - 1 : ( pane >= 14 ? pane - 5 : -1 ); }
float4 PaneImpact( int pane )
{
    if ( WholePaneImpact.w > 0.5 ) return WholePaneImpact;
    int index = PaneSlot( pane );
    if ( index < 0 || index >= WindowDamageCount ) return float4(0,0,0,0);
    if ( index >= 9 ) return NLWExtraPanes[index - 9];
    if ( pane <= 4 )
        return pane <= 2 ? (pane == 1 ? WindowImpact0 : WindowImpact1) : (pane == 3 ? WindowImpact2 : WindowImpact3);
    if ( pane == 9 ) return WindowImpact8;
    return pane <= 6 ? (pane == 5 ? WindowImpact4 : WindowImpact5) : (pane == 7 ? WindowImpact6 : WindowImpact7);
}

float2 GlassCellSeed( float2 cell )
{
	float3 p = frac( float3( cell.xyx ) * float3( 0.1031, 0.1030, 0.0973 ) );
	p += dot( p, p.yzx + 33.33 );
	return frac( (p.xx + p.yz) * p.zy );
}

float GlassFractureNoise( float2 p )
{
	float2 cell = floor( p );
	float2 weight = frac( p );
	weight = weight * weight * (3.0 - 2.0 * weight);
	float low = lerp( GlassCellSeed( cell ).x, GlassCellSeed( cell + float2( 1, 0 ) ).x, weight.x );
	float high = lerp( GlassCellSeed( cell + float2( 0, 1 ) ).x, GlassCellSeed( cell + 1.0 ).x, weight.x );
	return lerp( low, high, weight.y );
}

struct ShardCell
{
	float2 Prism;
	float Edge;
	float Variation;
};

ShardCell FindShard( float2 p )
{
	float2 tile = floor( p );
	float2 subpixel = frac( p );
	float2 distances = float2( 10.0, 10.0 );
	float2 nearest = 0.0;
	float2 next = 0.0;
	float2 seedCell = 0.0;
	[unroll] for ( int y = -1; y <= 1; ++y )
	{
		[unroll] for ( int x = -1; x <= 1; ++x )
		{
			float2 offset = float2( x, y );
			float2 seed = GlassCellSeed( tile + offset );
			float2 delta = offset + 0.025 + seed * 0.95 - subpixel;
			float d = dot( delta, delta );
			if ( d < distances.x )
			{
				distances = float2( d, distances.x );
				next = nearest;
				nearest = delta;
				seedCell = tile + offset;
			}
			else if ( d < distances.y )
			{
				distances.y = d;
				next = delta;
			}
		}
	}
	ShardCell cell;
	cell.Edge = (distances.y - distances.x) * (0.5 / max( length( next - nearest ), 0.12 ));
	cell.Prism = GlassCellSeed( seedCell + float2( 27, -39 ) ) * 2.0 - 1.0;
	cell.Variation = GlassCellSeed( seedCell + float2( -73, 52 ) ).x;
	return cell;
}

struct Fracture
{
	float2 Prism;
	float Crack;
	float Frost;
	float Hole;
};

Fracture GlassFracture( float2 p, float distanceToHit )
{
    float2 tile = float2( dot( p, float2(.53,-.28) ), dot( p, float2(.32,.68) ) );
    float width = max( fwidth(tile.x), fwidth(tile.y) );
    float resolved = 1.0 - smoothstep(0.30,0.93,width);
    float crush = 1.0 - smoothstep(0.45,7.0,distanceToHit);
    ShardCell cell = FindShard(tile);
    Fracture f;
    f.Prism = cell.Prism * resolved;
    f.Crack = (1.0-smoothstep(.011,.026+width*.52,cell.Edge))*resolved*(.28+crush*.55);
    f.Frost = saturate(.1+crush*.59+cell.Variation*.23*resolved);
    f.Hole = distanceToHit - (.62 + .64*cell.Variation);
    return f;
}

float3 RefractedGlass( PixelInput i, float3 view, float3 normal, float2 prism, bool fractured, inout float weight )
{
	if ( g_bDisableScreenSpaceEffects || g_matViewToProjection[3].w != 0.0 ) { weight = 0.0; return 0.0; }
	uint width, height;
	SceneColorCopy.GetDimensions( width, height );
	float2 size = float2( width, height ) * FrameBufferCopyRectangle.zw;
	if ( any( size * g_vInvViewportSize < 0.45 ) ) { weight = 0.0; return 0.0; }

	float3 tangent = normalize( cross( abs( normal.z ) < 0.94 ? float3( 0, 0, 1 ) : float3( 0, 1, 0 ), normal ) );
	float3 bitangent = cross( normal, tangent );
	float3 facet = normalize( normal + (tangent * prism.x + bitangent * prism.y) * 0.13 );
	float3 smoothRay = refract( -view, normal, 1.0 / 1.49 );
	float3 facetRay = refract( -view, facet, 1.0 / 1.49 );
	float gap = max( 0.0, dot( Depth::GetWorldPosition( i.vPositionSs.xy ) - g_vCameraPositionWs - i.vPositionWithOffsetWs, -view ) );
	float3 displacement = (smoothRay + view) * min( 0.75, gap * 0.04 );
	if ( fractured ) displacement += (facetRay - smoothRay) * min( 17.0, gap * 0.55 );
	displacement *= GlassRefraction;

	float4 origin = Position4WsToPs( float4( i.vPositionWithOffsetWs, 0.0 ) );
	float4 bent = Position4WsToPs( float4( i.vPositionWithOffsetWs + displacement, 0.0 ) );
	float2 delta = (bent.xy / max( bent.w, 1e-4 ) - origin.xy / max( origin.w, 1e-4 )) * float2( 0.5, -0.5 );
	float2 pixelOffset = delta / g_vInvViewportSize;
	float limit = fractured ? 7.5 : 1.0;
	pixelOffset *= min( 1.0, limit / max( length( pixelOffset ), 1e-4 ) );

	float2 viewportUv = CalculateViewportUv( i.vPositionSs.xy );
	float2 halfTexel = g_vInvViewportSize * 0.5;
	float2 uv = clamp( viewportUv + pixelOffset * g_vInvViewportSize, halfTexel, 1.0 - halfTexel );
	float2 tapOffset = (uv - viewportUv) / g_vInvViewportSize;
	// Avoid pulling nearer door frames or pillars into the transparent surface.
	float tapDepth = Depth::GetNormalized( i.vPositionSs.xy + tapOffset );
	float paneDepth = Depth::Normalize( i.vPositionSs.z );
	float behind = 1.0 - smoothstep( 0.0, 0.0008, tapDepth - paneDepth );
	weight *= behind * smoothstep( 0.12, 0.75, length( tapOffset ) );
	return SceneColorCopy.SampleLevel( g_sBilinearClamp, uv * FrameBufferCopyRectangle.zw, 0 ).rgb;
}

float3 GlassNormal( float3 position, float3 normal, float height )
{
	float3 x = ddx( position );
	float3 y = ddy( position );
	float3 u = cross( y, normal );
	float3 v = cross( normal, x );
	float jacobian = dot( x, u );
	float3 slope = (ddx( height ) * u + ddy( height ) * v) * sign( jacobian ) / max( abs( jacobian ), 1e-5 );
	return normalize( normal - slope * min( 1.0, 0.012 / max( length( slope ), 1e-5 ) ) );
}

float3 CabinSpace( PixelInput i, float3 position )
{
	float3 delta = position - i.CabinOrigin.xyz;
	float3 cabinUp = cross( i.CabinForward, i.CabinLeft );
	return float3( dot( delta, i.CabinForward ), dot( delta, i.CabinLeft ), dot( delta, cabinUp ) );
}

float CabinDistanceSquared( PixelInput i, float3 position )
{
	float3 p = CabinSpace( i, position ) / float3( 43.0, 31.0, 22.0 );
	return dot( p, p );
}

float3 WindowMud( float3 p, bool sidePane )
{
	[branch] if ( NLWSoilSlot < 4.5 ) return 0.0;
	float4 SoilBack = NLWSoilMap.Load( int3( 0, 0, 0 ) );
	float4 SoilForward = NLWSoilMap.Load( int3( 1, 0, 0 ) );
	float4 SoilWetness = NLWSoilMap.Load( int3( 2, 0, 0 ) );
	float4 SoilLift = NLWSoilMap.Load( int3( 3, 0, 0 ) );
	if ( dot( SoilBack + SoilForward, float4( 1, 1, 1, 1 ) ) <= 0.01 ) return 0.0;
	bool left = p.y > 0.0;
	float2 back = left ? SoilBack.xz : SoilBack.yw;
	float2 forward = left ? SoilForward.xz : SoilForward.yw;
	float2 wet = left ? SoilWetness.xz : SoilWetness.yw;
	float2 lift = left ? SoilLift.xz : SoilLift.yw;
	float front = smoothstep( SoilWheel2.x, SoilWheel0.x, p.x );
	float2 incoming = float2( saturate( back.x + forward.x * 0.16 ), saturate( forward.y + back.y * 0.16 ) );
	float amount = lerp( incoming.y * lerp( 0.25, 1.0, lift.y ), incoming.x * lerp( 0.25, 1.0, lift.x ), front );
	float nearSill = 1.0 - smoothstep( SoilGlassBelt - 1.5, SoilGlassBelt + (sidePane ? 6.5 : 10.0), p.z );
	float track = max( abs( SoilWheel0.y ), abs( SoilWheel2.y ) );
	float corner = smoothstep( max( 12.0, track * 0.40 ), max( 22.0, track * 0.79 ), abs( p.y ) );
	float edge = nearSill * (sidePane ? 0.72 : corner );
	float2 uv = (sidePane ? p.xz / float2( 71.0, 26.0 ) : float2( p.y, p.z - p.x * 0.35 ) / float2( 67.0, 29.0 ))
		+ float2( MudSeed, MudSeed * 0.73 );
	float2 sample = NorthlineSample( RoadMudMap, uv ).rg;
	float threshold = lerp( 0.79, 0.46, amount );
	float spots = smoothstep( threshold - 0.06, threshold + 0.07, sample.r );
	return float3( spots * edge * amount, sample.g, lerp( wet.y, wet.x, front ) );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	NorthlineClipOutlet( i.NorthlineCut );
	float3 position = i.vPositionWithOffsetWs + g_vHighPrecisionLightingOffsetWs.xyz;
	float3 radial = position - i.CabinOrigin.xyz;
	float3 geometricNormal = normalize( i.vNormalWs );
	float across = dot( radial, i.CabinLeft );
	bool sidePane = (abs( across ) > 14.0 || abs( i.GlassPane.x ) > 17.0)
		&& max( abs( dot( geometricNormal, i.CabinLeft ) ), i.GlassPane.y ) > 0.56;
	// Door windows have an interior and exterior mesh. Blending both faces exposes their depth seams.
	clip( sidePane && !i.face ? -1.0 : 1.0 );
	float broken = sidePane ? (i.GlassPane.x > 0.0 ? BrokenGlassZones.x : BrokenGlassZones.y) : BrokenGlassZones.z;
	clip( 0.5 - max( broken, BrokenGlassZones.w ) );

	int pane = (int)floor( i.vTextureCoords.x + 0.5 ) - 32;
    if ( pane == 10 && BrokenLampZones.x > 0.5 ) discard;
    if ( pane == 11 && BrokenLampZones.y > 0.5 ) discard;
    if ( pane == 12 && BrokenLampZones.z > 0.5 ) discard;
    if ( pane == 13 && BrokenLampZones.w > 0.5 ) discard;
    float4 damage = PaneImpact( pane );
    clip( 1.5 - damage.w );
	// Preserve the average dust film but drop the 1K wipe texture at range.
	float2 finish = float2( 0.5, 0.0224 );
	float3 normal = geometricNormal;
	[branch] if ( NorthlineDetail < 1.5 )
	{
		finish = NorthlineSample( GlassFinishMap, i.GlassFinishUv ).rg;
		normal = GlassNormal( i.vPositionWithOffsetWs, geometricNormal, (finish.r - 0.5) * 0.0025 );
	}
	float3 toEye = CalculatePositionToCameraDirWs( position );
	float interior = i.CabinOrigin.w * (1.0 - smoothstep( 0.72, 1.12, CabinDistanceSquared( i, g_vCameraPositionWs ) ));
	float3 outward = sidePane ? i.CabinLeft : i.CabinForward;
	outward *= dot( radial, outward ) < 0.0 ? -1.0 : 1.0;
	float outsideFacing = dot( normal, outward ) < 0.0 ? -dot( normal, toEye ) : dot( normal, toEye );
	// Fade the far side by its chassis direction. A vertex normal changing across the seam cannot punch a hole.
	float paneVisibility = sidePane ? lerp( 0.13, 1.0, smoothstep( -0.38, 0.12, dot( outward, toEye ) ) )
		: smoothstep( -0.11, 0.11, outsideFacing );
	float visibility = lerp( 1.0, lerp( paneVisibility, 1.0, interior ), i.CabinOrigin.w );
	float facing = dot( normal, toEye );
	if ( facing < 0.0 ) normal = -normal;
	float incidence = saturate( abs( facing ) );
	float grazing = 1.0 - incidence;
	float fresnel = 0.0426 + 0.9574 * pow( grazing, 5.0 );
	float laminatedReflection = 2.0 * fresnel / (1.0 + fresnel);
	float exteriorReflection = laminatedReflection + (sidePane ? 0.14 * grazing : 0.45 * pow( grazing, 0.78 ));
	bool localGlass = NorthlineSurface > 0.5;
	if ( localGlass ) exteriorReflection = min( 0.55, laminatedReflection + (sidePane ? 0.07 : 0.14) * grazing );
	float cabinReflection = 0.004 + 0.015 * grazing * grazing;
	float reflection = lerp( min( exteriorReflection, 0.83 ), cabinReflection, interior );
	float dust = finish.g * GlassSoiling;
	float roughness = (localGlass ? 0.065 : (sidePane ? 0.011 : 0.0035)) + dust * 0.035;
	float3 reflected = EnvMap::From( position, i.vPositionSs, normal, roughness.xx );
	// The engine cover has two skins and reinforcement ribs. Shade the outward face once.
	[branch] if ( NorthlineHoodFinish > 0.5 )
	{
		clip( i.face ? 1.0 : -1.0 );
		bool polymer = NorthlineHoodFinish > 1.5;
		float3 tint = polymer ? float3( 0.35, 0.32, 0.26 ) : float3( 0.055, 0.22, 0.29 );
		float haze = (polymer ? 0.045 : 0.083) + grazing * 0.04;
		float rim = saturate( (polymer ? 0.034 : 0.068) + pow( grazing, 3.0 ) * 0.72 );
		// Project in the lid's rest plane so each shard follows the hinge and detached panel.
		[branch] if ( !polymer && NorthlineHoodShattered > 0.5 )
		{
			float2 pane = i.GlassMudPosition.xy + i.GlassMudPosition.z * float2( 0.23, -0.31 );
			Fracture pieces = GlassFracture( pane * 0.72, 8.0 );
			float edge = saturate( pieces.Crack * 1.65 );
			float facet = saturate( 0.5 + dot( pieces.Prism, float2( 0.7, -0.5 ) ) );
			float opacity = saturate( 0.19 + 0.34 * pieces.Frost + 0.54 * edge + rim * 0.38 );
			float3 glass = lerp( float3( 0.056, 0.125, 0.15 ), reflected, 0.18 + facet * 0.36 );
			glass = lerp( glass, float3( 0.70, 0.91, 0.96 ), edge );
			return float4( glass * opacity, opacity );
		}
		if ( polymer ) reflected = EnvMap::From( position, i.vPositionSs, normal, float2( 0.23, 0.23 ) );
		return float4( reflected * rim + tint * haze, rim + haze * (1.0 - rim) );
	}

	[branch] if ( !localGlass && !sidePane && damage.w < 0.5 && interior < 0.15 && !g_bDisableScreenSpaceEffects && reflection > 0.10 && length( i.vPositionWithOffsetWs ) < 620.0 )
	{
		uint width, height;
		SceneColorCopy.GetDimensions( width, height );
		float2 copySize = float2( width, height ) * FrameBufferCopyRectangle.zw;
		if ( all( copySize * g_vInvViewportSize > 0.45 ) )
		{
			TraceResult hit = ScreenSpace::Trace( position + normal * 2.0, reflect( -toEye, normal ), 48 );
			if ( hit.Confidence > 0.0 )
			{
				float3 hitPosition = Depth::GetWorldPosition( hit.HitUv / g_vInvViewportSize );
				// The opaque copy also contains this car's seats, roof and body. They belong to transmission.
				float3 clearance = abs( CabinSpace( i, hitPosition ) ) - float3( 115.0, 41.0, 38.0 );
				float edge = max( clearance.x, max( clearance.y, clearance.z ) );
				float outside = lerp( 1.0, smoothstep( 0.0, 14.0, edge ), i.CabinOrigin.w );
				outside *= smoothstep( 10.0, 34.0, length( hitPosition - position ) );
				float3 local = SceneColorCopy.SampleLevel( g_sBilinearClamp, hit.HitUv * FrameBufferCopyRectangle.zw, 0 ).rgb;
				reflected = lerp( reflected, local, hit.Confidence * outside );
			}
		}
	}

	// Blend the live background once so the occupant and cabin get the same transmission.
	float thickness = (sidePane ? 0.060 : 0.030) / max( incidence, 0.38 );
	if ( localGlass ) thickness *= lerp( 2.8, 1.0, interior );
	float absorption = (thickness + dust * 0.025) * lerp( 1.0, 0.33, interior );
	float transmission = exp2( -absorption ) * (1.0 - reflection);
	float3 mud = WindowMud( i.GlassMudPosition, sidePane );
	float mudOpacity = mud.x * lerp( 0.61, 0.27, interior );
	float3 color = reflected * reflection;
	// Film sits behind the reflective surface, cracks and dirt. Keep the driver's view readable.
	[branch] if ( WindowTint.w > 0.0 )
	{
		float density = saturate( WindowTint.w ) * lerp( 0.98, 0.38, interior );
		float3 dye = saturate( WindowTint.rgb );
		float3 light = AmbientLight::From( position, i.vPositionSs, normal );
		color += transmission * density * dye * dye * (0.025 + 0.16 * light + 0.08 * reflected);
		transmission *= 1.0 - density;
	}
	// The glass shader already knows each pane ID. Project onto its rest pose so
// the port sticks to hinged windows, across both skins and all detail levels.
    int armored = PaneSlot( pane );
    [branch] if ( NLWVisor > 0.5 && armored >= 0 && ( armored < 9 || armored < NLWArmorPanes ) )
    {
        float4 slot = pane <= 4 ? (pane <= 2 ? (pane == 1 ? NLWSlot0 : NLWSlot1) : (pane == 3 ? NLWSlot2 : NLWSlot3))
            : (pane <= 6 ? (pane == 5 ? NLWSlot4 : NLWSlot5) : (pane == 7 ? NLWSlot6 : (pane == 8 ? NLWSlot7 : NLWSlot8)));
        [branch] if ( armored >= 9 ) slot = NLWExtraPanes[55 + armored - 9];
        bool flank = slot.z < 0;
        float2 p = float2( flank ? i.GlassMudPosition.x : i.GlassMudPosition.y, i.GlassMudPosition.z ) - slot.xy;
        float width = abs(slot.z);
        p.y -= slot.w * .11;
        float2 halfSlot = float2(width * (flank ? .76 : .86), max(.9, slot.w * (flank ? .21 : .25)));
        float2 edge = abs(p) - halfSlot;
        float gap = max(max(edge.x,edge.y), (edge.x+edge.y+.68)*.707);
        float aa = clamp(fwidth(gap)*.65,.025,.5);
        float shield = smoothstep(-aa,aa,gap) * (1.0-interior) * step(1.0,width);
        float seam = 1.0-smoothstep(.04,.12+aa,abs(gap-.62));
        float bevel = 1.0-smoothstep(.05,.21+aa,abs(gap-.30));
        float bolt = length(float2(frac((p.x+4.0)/8.0)*8.0-4.0, abs(p.y)-halfSlot.y-1.42));
        float pin = (1.0-smoothstep(.10,.22+aa,abs(bolt-.22))) * (1.0-smoothstep(.12,.49,aa));
        float3 ambient = AmbientLight::From(position, i.vPositionSs, normal);
        float3 finishSteel = float3(.035,.042,.041) * (.90+finish.r*.20+.19*step(0.0,p.y));
        finishSteel *= (1.0-.76*seam) * smoothstep(-.24,.4,gap);
        float3 metal = finishSteel * (ambient+.26) + reflected * (.034+grazing*.066)
                     + (bevel*.087+pin*.145) * (ambient+.2);
        // Keep the existing tint under the slit and restore it exactly on removal.
        float film = (1.0-interior)*.46;
        color = lerp(color*(1.0-film)+reflected*film*.12,metal,shield);
        transmission *= (1.0-shield)*(1.0-film);
    }

	bool fractured = damage.w > 0.5;
	float2 prism = 0.0;
	[branch] if ( fractured )
	{
		float3 fromHit = position - damage.xyz;
        float radius = length( fromHit );
        float3 cabinUp = cross( i.CabinForward, i.CabinLeft );
        float2 delta = float2( dot( fromHit, sidePane ? i.CabinForward : i.CabinLeft ), dot( fromHit, cabinUp ) );
        Fracture fracture = GlassFracture( i.GlassFinishUv * 34.0, radius );
        [branch] if ( radius < 20.0 )
        {
            float angle = atan2( delta.y, delta.x + 0.0001 );
            float spoke = abs( frac( angle * 1.750704 + 0.22*sin( angle*5.0 ) + 0.041*sin( radius*2.7 + angle*3.0 ) ) - 0.5 );
            float ray = (1.0-smoothstep(.016,.095,spoke*max(radius,1.0))) * (1.0-smoothstep(4.0,18.0,radius));
            fracture.Crack = max( fracture.Crack, ray );
            fracture.Frost += ray*.32;
        }
		clip( fracture.Hole );
		prism = fracture.Prism;
		float3 light = AmbientLight::From( position, i.vPositionSs, normal );
		float opacity = saturate( 0.12 + fracture.Frost * 0.27 + fracture.Crack * 0.20 );
		float3 haze = float3( 0.13, 0.27, 0.29 ) * (0.14 + light * 0.45) * opacity;
		float highlight = saturate( dot( prism, float2( 0.38, 0.57 ) ) + 0.20 );
		float3 edges = float3( 0.31, 0.47, 0.46 ) * (0.08 + light * 0.34 ) * fracture.Crack * (0.26 + highlight);
		color = color * 0.52 + haze + edges;
		transmission *= 1.0 - opacity;
	}
	[branch] if ( mudOpacity > 0.001 )
	{
		float3 earth = lerp( float3( 0.033, 0.024, 0.018 ), float3( 0.113, 0.082, 0.056 ), mud.y );
		earth *= lerp( 1.0, 0.56, mud.z );
		float3 light = AmbientLight::From( position, i.vPositionSs, normal );
		color = lerp( color, earth * (light + 0.16), mudOpacity );
	}
	transmission *= 1.0 - mudOpacity;
	float refraction = (fractured ? 0.82 : (localGlass ? 0.0 : 0.24)) * smoothstep( 0.45, 0.85, visibility ) * step( 0.001, GlassRefraction );
	[branch] if ( refraction > 0.0 )
	{
		float3 background = RefractedGlass( i, toEye, normal, prism, fractured, refraction );
		float refractedWeight = transmission * refraction;
		color += background * refractedWeight * (fractured ? float3( 0.86, 0.95, 0.95 ) : 1.0 );
		transmission -= refractedWeight;
	}
	return float4( color, 1.0 - transmission ) * visibility;
}

#endif // PS
