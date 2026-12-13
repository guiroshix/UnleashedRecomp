#pragma once

#include "../../../tools/XenosRecomp/XenosRecomp/shader_common.h"

#ifdef __spirv__

cbuffer PixelShaderConstants : register(b0, space5)
{
    float fZmin : packoffset(c0);
    float fZmax : packoffset(c1);
};

cbuffer SharedConstants : register(b0, space6)
{
    uint Tex0_ResourceDescriptorIndex : packoffset(c0.x);
    uint Tex1_ResourceDescriptorIndex : packoffset(c0.y);
    uint Tex2_ResourceDescriptorIndex : packoffset(c0.z);
    uint Tex3_ResourceDescriptorIndex : packoffset(c0.w);
    uint Tex4_ResourceDescriptorIndex : packoffset(c1.x);

    uint Tex0_SamplerDescriptorIndex : packoffset(c4.x);
    uint Tex1_SamplerDescriptorIndex : packoffset(c4.y);
    uint Tex2_SamplerDescriptorIndex : packoffset(c4.z);
    uint Tex3_SamplerDescriptorIndex : packoffset(c4.w);
    uint Tex4_SamplerDescriptorIndex : packoffset(c5.x);

    DEFINE_SHARED_CONSTANTS();
};

#else

cbuffer PixelShaderConstants : register(b1, space4)
{
    float fZmin : packoffset(c0);
    float fZmax : packoffset(c1);
};

cbuffer SharedConstants : register(b2, space4)
{
    uint Tex0_ResourceDescriptorIndex : packoffset(c0.x);
    uint Tex1_ResourceDescriptorIndex : packoffset(c0.y);
    uint Tex2_ResourceDescriptorIndex : packoffset(c0.z);
    uint Tex3_ResourceDescriptorIndex : packoffset(c0.w);
    uint Tex4_ResourceDescriptorIndex : packoffset(c1.x);
    
    uint Tex0_SamplerDescriptorIndex : packoffset(c4.x);
    uint Tex1_SamplerDescriptorIndex : packoffset(c4.y);
    uint Tex2_SamplerDescriptorIndex : packoffset(c4.z);
    uint Tex3_SamplerDescriptorIndex : packoffset(c4.w);
    uint Tex4_SamplerDescriptorIndex : packoffset(c5.x);
    
    DEFINE_SHARED_CONSTANTS();
};

#endif

#define bCsc (g_Booleans & (1 << (16 + 0)))
#define bAmv (g_Booleans & (1 << (16 + 1)))
#define bZmv (g_Booleans & (1 << (16 + 2)))
 
struct VertexShaderInput
{
    [[vk::location(0)]] float4 ObjPos : POSITION;
    [[vk::location(4)]] float2 UV : TEXCOORD;
};

struct Interpolators
{
    float4 ProjPos : SV_Position;
    float2 UV : TEXCOORD0;
};

struct PixelShaderOutput
{
    float4 Color : SV_Target0;
    float Depth : SV_Depth;
};
