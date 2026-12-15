#pragma once

#include "copy_common.hlsli"

Texture2DMS<float4, SAMPLE_COUNT> g_Texture2DMSDescriptorHeap[UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE] : register(t0, space0);

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)
#define HASWELL_V04_STATIC_HELPER_SLOT 0u
#else
#define HASWELL_V04_STATIC_HELPER_SLOT (g_PushConstants.ResourceDescriptorIndex)
#endif

float4 main(in float4 position : SV_Position) : SV_Target
{
    float4 result = g_Texture2DMSDescriptorHeap[HASWELL_V04_STATIC_HELPER_SLOT].Load(int2(position.xy), 0);
    
    [unroll] for (int i = 1; i < SAMPLE_COUNT; i++)
        result += g_Texture2DMSDescriptorHeap[HASWELL_V04_STATIC_HELPER_SLOT].Load(int2(position.xy), i);

    return result / SAMPLE_COUNT;
}
