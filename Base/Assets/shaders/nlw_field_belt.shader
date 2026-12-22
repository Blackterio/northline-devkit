// HEADER: Description = "Northline articulated tread";
#include "sbox/pass.slangh"
Mode( Forward );
Mode( Depth, S_MODE_DEPTH );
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
#include "nlw_field_rollers.slangh"
#if ( PROGRAM == VFX_PROGRAM_VS )
// Profile shared with Equipment.py. XY = position, ZW = outward normal.
float4 TrackPath(float phase)
{
    const float a=.419453067;
    const float turn=9*(3.14159265-a);
    const float run=24.979992;
    float span=Belt.x;
    float halfArc=span+turn+run+7*a+span-22;
    float d=frac(phase)*2*halfArc;
    float s=d>halfArc?-1.0:1.0;
    d=min(d,2*halfArc-d)-span;
    if(d<0)return float4(s*(span+d),-14,0,-1);
    if(d<turn)
    {
        float2 n=float2(s*sin(d/9),-cos(d/9));
        return float4(float2(s*span,-5)+9*n,n);
    }
    if(d<turn+run)
    {
        float2 n=float2(s*sin(a),cos(a));
        return float4(float2(s*span,-5)+9*n+float2(-s*cos(a),sin(a))*(d-turn),n);
    }
    if(d<turn+run+7*a)
    {
        float t=a-(d-turn-run)/7;
        float2 n=float2(s*sin(t),cos(t));
        return float4(float2(s*(span-22),7)+7*n,n);
    }
    return float4(s*(halfArc-d-span),14,0,1);
}
// Height and slope between roller contact patches. The drive wheels are fixed
// so the two end spans interpolate to zero with a horizontal tangent.
float2 LowerRun(float x)
{
    float end=Belt.x-12.5;
    int last=Belt.x>40?9:3;
    float pitch=2.0*end/last;
    float u=clamp((x+end)/pitch,0.0,float(last));
    int id=min(int(u),last-1);
    float t=u-id;
    float a=RollerTravel(id);
    float b=RollerTravel(id+1);
    if(abs(x)>end)
    {
        pitch=12.5;
        t=saturate((abs(x)-end)/pitch);
        pitch*=sign(x);
        a=x<0?a:b;
        b=0;
    }
    return float2(lerp(a,b,t*t*(3-2*t)),(b-a)*6*t*(1-t)/pitch);
}
[shader("vertex")] PixelInput MainVs(VertexInput i)
{
    if(Belt.y<=0.0)return FinalizeVertex(ProcessVertex(i));
    float phase=i.vTexCoord.x*4.0/Belt.y;
    float4 a=TrackPath(phase);
    float4 b=TrackPath(phase-(frac(Belt.z+.5)-.5)/Belt.y);
    float thickness=dot(i.vPositionOs.xz-a.xy,a.zw);
    if(b.w<0 && abs(b.x)<=Belt.x)
    {
        float2 h=LowerRun(b.x);
        b.y+=h.x;
        b.zw=normalize(float2(h.y,-1.0));
    }
    i.vPositionOs.xz=b.xy+b.zw*thickness;
    return RollingVertex(i,float2(dot(a.zw,b.zw),a.w*b.z-a.z*b.w));
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "sbox/classes/light.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGB, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
    Material m=Material::Init(i);
    m.Roughness=.65;
    #if S_MODE_DEPTH
    return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
    #else
    m.Albedo=g_tColor.Sample(g_sAniso,i.vTextureCoords.xy).rgb;
    float steel=saturate((m.Albedo.r-.035)*6);
    m.Metalness=.12+steel*.63;
    m.Roughness=.74-steel*.32;
    return ShadingModelStandard::Shade(i,m);
    #endif
}
#endif
