// Northline | UV0 artwork, UV1.x baked occlusion, UV1.y material region.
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
[shader("vertex")] PixelInput MainVs(VertexInput i)
{
 PixelInput o=ProcessVertex(i);
 o.vTextureCoords.zw=i.vTexCoord2;
 return FinalizeVertex(o);
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
Texture2D g_tColor < Channel( RGBA, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
// km/h / 320, RPM / 10000, tank fraction and redline / 10000.
float4 NLWCabin < Attribute("NLWCabin"); Default4(0,0,1,.8); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 Material m=Material::Init(i);
 float2 uv=i.vTextureCoords.xy;
 float4 t=g_tColor.Sample(g_sAniso,uv);
 float ao=1-.82*saturate(i.vTextureCoords.z);
 float zone=round(i.vTextureCoords.w*16);
 m.Roughness=clamp(t.a,.28,.87);
 #if S_MODE_DEPTH
 return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
 #else
 float2 texel=uv*2048;
 float aa=clamp(max(length(ddx(texel)),length(ddy(texel))),1,20);
 m.Metalness=zone==4?.44:.025;
 m.Albedo=t.rgb*ao;
 m.AmbientOcclusion=ao;
 if(zone==1 || zone==2 || zone==11 || zone==12 || zone==13)
 {
    bool tank=zone==11;
    bool speed=zone==1 || zone==12;
    float2 p=texel-float2(speed||tank?256:768,tank?1280:256);
    float r=length(p);
    float sweep=tank?3.926991:4.712389;
    float angle=(saturate(tank?NLWCabin.z:speed?NLWCabin.x:NLWCabin.y)-.5)*sweep;
    float2 direction=float2(sin(angle),-cos(angle));
    float d=dot(direction,p);
    float width=abs(dot(float2(-direction.y,direction.x),p));
    float pointer=saturate(.5+(9-.024*d-width)/aa)*saturate(.5+(126-abs(d-89))/aa);
    float3 ink=t.rgb;
    if(zone>=12)ink=(1-ink)*.56;
    if(tank && NLWCabin.z<=.18)ink*=float3(2,.25,.08);
    if(zone==2 || zone==13)
    {
        float a=atan2(p.x,-p.y)/sweep+.5;
        if(a>=NLWCabin.w && a<=1 && r>185 && r<233)ink=float3(.94,.054,.009)*(.18+ink.r);
    }
    float pin=saturate(.5+(21-r)/aa);
    ink=lerp(lerp(ink,float3(1,.058,.012),pointer),float3(.038,.03,.021),pin);
    m.Albedo=ink*.35*ao;
    m.Emission=ink*1.35;
    m.Roughness=.46;
 }
 else if(zone==3)
 {
    float fuel=saturate(NLWCabin.z);
    float row=(texel.y-83)/33;
    float bar=saturate(.5+(34-abs(texel.x-1088))/aa)*saturate(.5+(12-abs(frac(row)*33-12))/aa);
    float lit=row>=0 && row<8 && 7-floor(row)<fuel*8 ? bar : 0;
    float3 color=fuel<=.18?float3(2,.065,.012):float3(1.75,.71,.12);
    m.Emission=lit*color+t.rgb*(texel.y>406?color:float3(1,1,1));
 }
 else if(zone==4){ m.Albedo*=1.65; m.Emission=t.rgb*.16; }
 else if(zone==5) m.Emission=t.rgb*.44;
 else if(zone==6) m.Albedo*=float3(2.6,.63,.45);
 else if(zone==7) m.Albedo*=float3(2.4,1.15,.52);
 else if(zone==8) m.Albedo*=float3(1.65,1.67,1.72);
 else if(zone==9) m.Albedo*=float3(4,1.4,.21);
 else if(zone==10) m.Albedo*=.43;
 else if(zone==14) m.Albedo*=float3(2.2,.95,.32)*(.95+.22*sin(texel.y*.8+sin(texel.x*.045+texel.y*.03)*8));
 else if(zone==15) m.Albedo*=.68+.21*cos((texel.x+texel.y)*.45)*sin((texel.x-texel.y)*.38);
 return ShadingModelStandard::Shade(i,m);
 #endif
}
#endif
