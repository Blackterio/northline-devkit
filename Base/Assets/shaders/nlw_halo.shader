// Northline | overlapping additive spots along each illuminated channel.
#include "sbox/pass.slangh"
Mode( Forward );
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
 return FinalizeVertex(ProcessVertex(i));
}
#endif
#if ( PROGRAM == VFX_PROGRAM_PS )
float NLWCharge < Attribute("NLWCharge"); Default(0); >;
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
[shader("pixel")] float4 MainPs(PixelInput i) : SV_Target0
{
 float charge=saturate(NLWCharge);
 float2 q=(i.vTextureCoords.xy*2-1)/(.31+.69*charge);
 float r2=dot(q,q);
 float glow=(exp2(-13*r2)+.18*exp2(-4.7*r2))*(1-smoothstep(.55,1,r2));
 return float4(float3(.014,.36,1)*glow*(.135+.33*charge),0);
}
#endif
