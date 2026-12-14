#pragma once

#include "../imgui/imgui_common.h"

struct PushConstants
{
    float2 BoundsMin;
    float2 BoundsMax;
    uint GradientTopLeft;
    uint GradientTopRight;
    uint GradientBottomRight;
    uint GradientBottomLeft;
    uint ShaderModifier;
    uint Texture2DDescriptorIndex;
    float2 DisplaySize;
    float2 InverseDisplaySize;
    float2 Origin;
    float2 Scale;
    float2 ProceduralOrigin;
    float Outline;
};

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)
// Haswell's Vulkan fallback binds a complete, fixed-size descriptor array per draw.
Texture2D<float4> g_Texture2DDescriptorHeap[16] : register(t0, space0);
SamplerState g_SamplerDescriptorHeap[16] : register(s0, space1);
#else
Texture2D<float4> g_Texture2DDescriptorHeap[] : register(t0, space0);
SamplerState g_SamplerDescriptorHeap[] : register(s0, space1);
#endif
[[vk::push_constant]] ConstantBuffer<PushConstants> g_PushConstants : register(b0, space2);

struct Interpolators
{
    float4 Position : SV_Position;
    float2 UV : TEXCOORD;
    float4 Color : COLOR;
};
