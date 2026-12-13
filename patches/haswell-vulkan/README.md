# Experimental Haswell Vulkan path

This branch targets the reported Intel HD Graphics 4600 / Mesa HasVK setup.
It is an opt-in experiment, not a claim that the game is already playable.

## Pinned sources

- UnleashedRecomp base: `4d0ca156021e67ff9412d0ec3c1beb34bcee5b8a`
- Plume submodule: `11926860e878e68626ea99ec88562ce2b8badc4f`
- XenosRecomp submodule: `70a084c2392378818a4da4086e8e3420b4c3ea8d`

The Plume compatibility patches in this folder were taken from the Free-Riders-Recompiled patch series, which pins the same Plume commit. The BDA entry-point and descriptor-indexing test-switch patches are prerequisites used by that series' optional-feature patch. One small additional patch prevents Plume from calling the BDA entry point when the feature is unavailable.

## Enable

Initialize the pinned submodules, then configure:

```bash
git submodule update --init --recursive
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DUNLEASHED_RECOMP_HASWELL_VULKAN=ON
```

The option applies the Plume patches automatically before Plume is added to the build. It is OFF by default and does not change D3D12 builds.

The script first verifies the Plume gitlink SHA, then checks patch markers, so re-running CMake does not apply the same patch twice. If a patch cannot be applied cleanly, configuration stops rather than silently changing unrelated code.

## What this first stage changes

- Keeps only `VK_KHR_swapchain` as a required device extension.
- Makes Scalar Block Layout and Buffer Device Address optional, respecting the Vulkan 1.2 promoted feature structs and feature bits.
- Makes Robustness 2 and sampler mirror-clamp optional, using Plume's placeholder-buffer and sampler fallback paths.
- Adds Plume's dynamic uniform-buffer descriptor range type for the next renderer/shader stage.
- Makes `VulkanBuffer::getDeviceAddress()` return zero without calling the Vulkan entry point when BDA is not enabled.

## Important limitation

**This stage only addresses Plume device creation and prepares the RHI for the replacement path. It does not make UnleashedRecomp playable on a device without BDA or descriptor indexing.**

The current Unleashed renderer still places physical buffer addresses in push constants and the current shader cache contains SPIR-V generated for that ABI. The current descriptor heap layouts are also unbounded. The next implementation stages must:

1. Replace the Vulkan shader constant ABI with dynamic uniform buffers and regenerate/rebuild the SPIR-V shader cache.
2. Replace the unbounded texture/sampler descriptor heaps with a bounded per-draw descriptor path for the game's 16 texture/sampler slots.

Until those stages land, a run may pass the original "missing extension" check but still fail during shader or descriptor initialization. That is an expected diagnostic boundary, not a successful rendering test.

## Revert

The option is opt-in. To revert the Plume working-tree changes manually:

```bash
git -C thirdparty/plume reset --hard 11926860e878e68626ea99ec88562ce2b8badc4f
```

This only resets the Plume submodule working tree to its pinned commit. Do not use it if you have other local modifications inside that submodule that you need to keep.
