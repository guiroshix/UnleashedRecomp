#pragma once

struct PushConstants
{
    uint ResourceDescriptorIndex;
};

[[vk::push_constant]] ConstantBuffer<PushConstants> g_PushConstants : register(b3, space4);

#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)
#define UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE 16
#else
#define UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE
#endif
