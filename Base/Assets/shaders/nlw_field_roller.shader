// HEADER: Description = "Northline suspended road wheels";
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
[shader("vertex")] PixelInput MainVs(VertexInput i)
{
    // The chassis and running gear share a single draw and an unmodified UV atlas.
    if(i.vTexCoord.x>=0.0)return FinalizeVertex(ProcessVertex(i));
    i.vTexCoord.x+=1.0;
    if(Belt.y<=0.0)return FinalizeVertex(ProcessVertex(i));
    float x=i.vPositionOs.x;
    // The sprocket's nearest vertex is 7.58 from its centre, the last roller
    // ends 8.05 short of it. Both meshes use the same end geometry.
    bool endWheel=abs(x)>Belt.x-7.8;
    float end=Belt.x-12.5;
    float count=Belt.x>40?9.0:3.0;
    float pitch=2.0*end/count;
    int station=int(clamp(round((x+end)/pitch),0.0,count));
    float2 center=endWheel?float2(sign(x)*Belt.x,-5.0):float2(station*pitch-end,-8.25);
    float angle=Belt.w/(endWheel?8.90:4.45);
    float2 cs=float2(cos(angle),sin(angle));
    i.vPositionOs.xz=center+RotateTrackXZ(i.vPositionOs.xz-center,cs);
    if(!endWheel)i.vPositionOs.z+=RollerTravel(station);
    return RollingVertex(i,cs);
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
#include "sbox/pixel.slangh"
#include "sbox/classes/light.slangh"
CreateInputTexture2D( TextureColor, Srgb, 8, "", "_color", "", Default3( 1, 1, 1 ) );
CreateInputTexture2D( TextureNormal, Linear, 8, "NormalizeNormals", "_normal", "", Default3( .5, .5, 1 ) );
CreateInputTexture2D( TextureRoughness, Linear, 8, "", "_rough", "", Default3( .5, .5, .5 ) );
CreateInputTexture2D( TextureMetalness, Linear, 8, "", "_metal", "", Default3( .5, .5, .5 ) );
Texture2D g_tColor < Channel( RGB, Box( TextureColor ), Srgb ); OutputFormat( BC7 ); SrgbRead( true ); >;
Texture2D g_tNormal < Channel( RGB, Box( TextureNormal ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D g_tRough < Channel( RGB, Box( TextureRoughness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
Texture2D g_tMetal < Channel( RGB, Box( TextureMetalness ), Linear ); OutputFormat( BC7 ); SrgbRead( false ); >;
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
    Material m=Material::Init(i);
    float2 uv=i.vTextureCoords.xy;
    m.Roughness=g_tRough.Sample(g_sAniso,uv).r;
    m.Normal=TransformNormal(DecodeNormal(g_tNormal.Sample(g_sAniso,uv).rgb),i.vNormalWs,i.vTangentUWs,i.vTangentVWs);
    #if S_MODE_DEPTH
    return DepthNormals::Output(m.Normal,m.Roughness,m.Opacity);
    #else
    m.Albedo=g_tColor.Sample(g_sAniso,uv).rgb;
    m.Metalness=g_tMetal.Sample(g_sAniso,uv).r;
    return ShadingModelStandard::Shade(i,m);
    #endif
}
#endif
