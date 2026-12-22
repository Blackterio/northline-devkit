// Northline • one opaque material. No dynamic textures or per-character meshes.
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
BoolAttribute( NeedsLightProbe, true );
#include "sbox/common_features.slangh"
#include "sbox/shared.slangh"
struct VertexInput
{
    #include "sbox/common_vertex_input.slangh"
};
struct PixelInput
{
    #include "sbox/common_pixel_input.slangh"
};
#if ( PROGRAM == VFX_PROGRAM_VS )
#include "sbox/vertex.slangh"
[shader( "vertex" )] PixelInput MainVs( VertexInput i )
{
    return FinalizeVertex( ProcessVertex( i ) );
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "Color", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
// gear glyph, whole percent, tachometer sweep, shift lamp
float4 NLWIndicator < Attribute("NLWIndicator"); Default4(10,100,0,0); >;

float3 NLWDigit(float2 p, float id, float lod)
{
    float2 cell = float2(frac(id*.5)*192, floor(id*.5)*128);
    float2 pos = clamp(p+.5,0.0,1.0)*float2(94,126);
    float2 uv = (float2(833,1)+cell+pos)/1024;
    float2 light = g_tColor.SampleLevel(g_sBilinearClamp,uv,lod).rg;
    float inside = max(abs(p.x),abs(p.y)) < .5 ? 1 : 0;
    return inside*(float3(4.4,.225,.065)*light.x+float3(1.65,.018,.002)*light.y);
}
[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
    float2 uv=i.vTextureCoords.xy;
    float zone=floor(uv.x);
    uv.x=frac(uv.x);
    float2 p=uv*1024-float2(465,468.72);
    float footprint=max(length(ddx(p)),length(ddy(p)));
    float lod=clamp(log2(max(.001,footprint)),0.0,4.0);
    float4 coat=g_tColor.SampleLevel(g_sBilinearClamp,uv,lod);
    Material m=Material::Init(i);
    m.Albedo=coat.rgb;
    m.Roughness=clamp(coat.a,.16,.74);
    m.Metalness=zone>4.5?0.03:.78;
    m.Emission=coat.rgb*.17;
    if(zone==1)
    {
        float r=length(p);
        float angle=atan2(p.x,-p.y);
        float sweep=(angle+2.324779)/4.649557;
        float rpm=saturate(NLWIndicator.z);
        float aa=clamp(footprint,.8,11.0);
        // Forty incandescent windows under glass, plus a continuous moving index.
        float window=saturate(.5+(16-abs(r-210))/aa);
        float split=saturate(.5+(.44-abs(frac(sweep*40)-.5))*24/aa);
        float filled=saturate(.5+(rpm-sweep)*975/aa)*step(0,sweep)*step(sweep,1);
        float d=abs(sweep-rpm)*975;
        float pointer=saturate(.5+(4.5+.15*(210-r)-d)/aa)*saturate(.5+(29-abs(r-210))/aa);
        float3 filament=lerp(float3(2.6,.245,.052),float3(3.3,.018,.008),smoothstep(.68,.88,sweep));
        float3 arc=filament*filled*(window*split+.135*exp(-abs(r-210)*.06));
        arc+=float3(5,1.08,.29)*pointer;
        float3 digit=NLWDigit((p+float2(0,5))/float2(176,238),NLWIndicator.x,lod-.8);
        float3 printLight=coat.rgb*(.25+coat.a*1.7);
        float scan=1-.1*saturate(1-footprint/5)*step(.76,frac(p.y/5));
        m.Albedo*=.18;
        m.Metalness=0;
        m.Roughness=.36;
        m.Emission=(printLight+digit+arc)*scan+float3(.093,.002,.001)*exp(-r*.009);
    }
    else if(zone==2)
    {
        p.y-=370.84;
        float fuel=NLWIndicator.y;
        float digits=fuel>=100?3:fuel>=10?2:1;
        float2 slot=float2(p.x/58+(digits+2)*.5,p.y/99);
        float index=floor(slot.x);
        float number=floor(fuel/pow(10.0,max(0.0,digits-index)));
        float id=index<1?13:(index>digits?12:number-10*floor(number*.1));
        float3 fuelLight=NLWDigit(float2(frac(slot.x)-.5,slot.y),id,lod+.5);
        m.Emission=coat.rgb+.98*fuelLight*step(0,index)*step(index,digits+1);
        m.Metalness=0;
        m.Roughness=.34;
    }
    else if(zone==3)
    {
        float hot=saturate(1-length(p-float2(-310.98,-315.36))/73);
        float3 ruby=coat.rgb*float3(13,2,1)+float3(4,.98,.17)*hot*hot;
        m.Metalness=.12;
        m.Roughness=.24;
        m.Emission=coat.rgb*.23+NLWIndicator.w*ruby;
    }
    else if(zone>=4)
    {
        if(zone>4.5)m.Albedo*=.17;
        m.Emission=m.Albedo*.09;
    }
    return ShadingModelStandard::Shade(i,m);
}
#endif
