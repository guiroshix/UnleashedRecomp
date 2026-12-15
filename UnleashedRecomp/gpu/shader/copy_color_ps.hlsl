#include "copy_common.hlsli"

Texture2D<float4> g_Texture2DDescriptorHeap[UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE] : register(t0, space0);

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)
#define HASWELL_V04_STATIC_HELPER_SLOT 0u
#else
#define HASWELL_V04_STATIC_HELPER_SLOT (g_PushConstants.ResourceDescriptorIndex)
#endif

float4 main(in float4 position : SV_Position) : SV_Target
{
    return g_Texture2DDescriptorHeap[HASWELL_V04_STATIC_HELPER_SLOT].Load(int3(position.xy, 0));
}
