#include "../../../tools/XenosRecomp/XenosRecomp/shader_common.h"

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)

cbuffer SharedConstants : register(b0, space6)
{
    float3 g_Gamma;
    uint g_TextureDescriptorIndex;
    int2 g_ViewportOffset;
    int2 g_ViewportSize;
};

#elif defined(__spirv__)

#define g_Gamma vk::RawBufferLoad<float3>(g_PushConstants.SharedConstants + 0)
#define g_TextureDescriptorIndex vk::RawBufferLoad<uint>(g_PushConstants.SharedConstants + 12)

#define g_ViewportOffset vk::RawBufferLoad<int2>(g_PushConstants.SharedConstants + 16)
#define g_ViewportSize vk::RawBufferLoad<int2>(g_PushConstants.SharedConstants + 24)

#else

cbuffer SharedConstants : register(b2, space4)
{
    float3 g_Gamma;
    uint g_TextureDescriptorIndex;
    int2 g_ViewportOffset;
    int2 g_ViewportSize;
};

#endif

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)
#define HASWELL_V04_STATIC_HELPER_SLOT 0u
#else
#define HASWELL_V04_STATIC_HELPER_SLOT (g_TextureDescriptorIndex)
#endif

float4 main(in float4 position : SV_Position) : SV_Target
{
    Texture2D<float4> texture = g_Texture2DDescriptorHeap[HASWELL_V04_STATIC_HELPER_SLOT];
    
    int2 movedPosition = int2(position.xy) - g_ViewportOffset;
    bool boxed = any(movedPosition < 0) || any(movedPosition >= g_ViewportSize);
    if (boxed) movedPosition = 0;
    
    float4 color = boxed ? 0.0 : texture.Load(int3(movedPosition, 0));
    color.rgb = pow(color.rgb, g_Gamma);
    return color;
}
