# Haswell Vulkan bounded descriptors

Status: implementation in progress on `experimental/haswell-bounded-descriptors`.

## Why

The target Intel HasVK device reports no Vulkan descriptor indexing, runtime descriptor arrays, partially-bound descriptors, or non-uniform sampled-image indexing. The default renderer's unbounded heaps (65,536 textures and 1,024 samplers) therefore cannot be used on this device.

The game has 16 texture slots and 16 sampler slots in its guest state. The fallback uses those slots as the fixed descriptor-array indices and binds fully populated descriptor sets for each draw. It does not emulate descriptor indexing or pretend that missing device features exist.

## ABI

For the main game pipeline layout:

| Set | Binding | Contents | Count |
|---|---:|---|---:|
| 0 | 0 | 2D sampled images | 16 |
| 1 | 0 | 3D sampled images | 16 |
| 2 | 0 | Cube sampled images | 16 |
| 3 | 0 | Samplers | 16 |
| 4 | 0 | Vertex shader constants, dynamic UBO | 1 |
| 5 | 0 | Pixel shader constants, dynamic UBO | 1 |
| 6 | 0 | Shared constants, dynamic UBO | 1 |

Every element in every descriptor array must be initialized before binding. Null entries use dimension-compatible zero-reading textures and a valid default sampler. The shader indices in the uploaded shared-constants block become the local slot numbers 0 through 15; the host-side shadow state continues to retain global resource identifiers for change tracking.

The ImGui layout is separate: set 0 is a 16-entry 2D texture array and set 1 is a 16-entry sampler array. Its font-atlas bit remains a shader mode flag; the descriptor index itself is always the local slot 0 in the bounded path.

## Shader declaration coverage

The bounded ABI must apply to every descriptor array, not only the main Xenos-generated shader heap:

- XenosRecomp's `shader_common.h`: fixed 16-entry 2D, 3D, cube and sampler arrays for the guest renderer.
- `imgui_common.hlsli`: fixed 16-entry 2D and sampler arrays for ImGui.
- `copy_color_ps.hlsl` and `copy_depth_ps.hlsl`: fixed 16-entry source texture arrays for stretch/copy helpers.
- `resolve_msaa_color.hlsli` and `resolve_msaa_depth.hlsli`: fixed 16-entry multisampled source texture arrays for color and depth resolves.

The four copy/resolve shader declarations share `UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE` from `copy_common.hlsli`. The macro expands to 16 only for Haswell Vulkan SPIR-V builds and to an empty array size for the original runtime-array path. The DXIL and ordinary Vulkan paths therefore retain their prior declarations.

The required compiler-side check is that these Haswell SPIR-V modules contain fixed `OpTypeArray` declarations with length 16 and do not require `RuntimeDescriptorArray`, `DescriptorIndexing`, `NonUniform` or partially-bound descriptor features. This still needs to be verified from generated SPIR-V.

## Implementation sequence

1. **Shader ABI:** use fixed-size arrays only for SPIR-V builds with `UNLEASHED_RECOMP_HASWELL_VULKAN`; retain runtime arrays for all normal builds and D3D12. Confirm the compiler emits fixed `OpTypeArray` declarations and no descriptor-indexing capabilities.
2. **Main renderer:** maintain the 16 bound resources by dimensionality, build a per-frame descriptor-set cache keyed by Vulkan image-view and sampler handles, and bind the matching four sets immediately before each guest draw. Keep set contents immutable until the frame fence has completed; reset that frame's descriptor pools only after its fence is waited.
3. **Helper pipelines:** bind bounded sets for stretch-rect and MSAA resolve copies, gamma correction, and ImGui. These pipelines use different layouts and must not accidentally bind a descriptor set from the main layout.
4. **Limits and validation:** check sampled-image/sampler counts, run the source-level shader ABI contract check, check dynamic uniform-buffer limits during device initialization, align dynamic offsets to `minUniformBufferOffsetAlignment`, run Vulkan validation, and test in order: device creation, renderer initialization, shader/pipeline creation, first frame, title/menu, stage loading, gameplay.

## Guardrails

- This fallback is active only for the opt-in Linux Haswell Vulkan build. The default descriptor-indexing path and D3D12 behavior must remain unchanged.
- Do not set descriptor-indexing feature bits to true when the driver reports false.
- Do not use update-after-bind, variable descriptor counts, or partially-bound descriptor flags for bounded sets.
- A descriptor set must never be updated after it has been bound for work that may still be in flight.
- Do not claim success from a compile-only result. Record build, validation-layer and runtime results separately.

## Implementation notes

The renderer keeps the original descriptor-indexed path when the Haswell option is OFF. In the opt-in path it stores the selected Vulkan image views by guest texture slot and remaps the uploaded `SharedConstants` indices to that slot. Per-frame descriptor pools are reset only after the matching command fence completes. Resource destruction continues through the renderer's existing deferred-destruction queue: `ProcBeginCommandList` processes `g_tempResources[g_frame]` only after that frame's fence has been waited and the bounded descriptor caches have been reset. The fallback does not add an extra `GuestResource::AddRef/Release` pair, because that internal `Release()` only decrements the guest refcount and does not invoke the guest destruction hook.

The device creation code in the pinned Plume revision passes the queried `VkPhysicalDeviceFeatures` through to `vkCreateDevice`. Therefore the driver's advertised `shaderSampledImageArrayDynamicIndexing` core feature is enabled when supported; the fallback does not require or enable non-uniform descriptor indexing.

## Current checkpoints

- [x] Dedicated branch created from `experimental/haswell-vulkan`.
- [x] Confirmed the fork's Plume pin matches the Free Riders reference pin.
- [x] Fixed-size game, ImGui, copy and MSAA resolve shader declarations are wired into the opt-in build path.
- [x] Per-frame descriptor-set caches and local-slot constant remap are implemented in `video.cpp`; cache reset is ordered before the existing frame-deferred resource destruction.
- [x] Dynamic UBO alignment uses the device's `minUniformBufferOffsetAlignment`, and startup checks the required descriptor counts and UBO range.
- [x] A source-level shader ABI validator is run by the dedicated workflow before the private-assets credential gate.
- [x] Gamma, stretch/resolve and ImGui helper bindings are implemented.
- [ ] Generated SPIR-V reflection: fixed array lengths and absence of descriptor-indexing capabilities (not run).
- [ ] Build and SPIR-V reflection checks (not run in this environment).
- [ ] HD 4600 runtime validation (not run).
