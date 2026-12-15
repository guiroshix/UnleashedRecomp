# Haswell v0.1.0 – First playable snapshot

After a lot of build errors, black textures and Vulkan experiments, Sonic Unleashed Recompiled is finally playable on my Intel HD 4600.

**Tag:** [haswell-v0.1.0-playable](https://github.com/guiroshix/UnleashedRecomp/tree/haswell-v0.1.0-playable)

## What changed

- HasVK compatibility through dynamic uniform buffers and fixed descriptor arrays.
- Renderer descriptor caching and binding optimizations.
- XenosRecomp shader and constant-buffer fixes.
- Fixed white menu assets.
- Optional alpha-testing fallback for transparency artifacts.
- Static indexing for auxiliary shaders and exported Plume/XenosRecomp patches.

## Tested on

Intel Core i5-4570, Intel HD Graphics 4600, 8 GB DDR3, Linux Mint with Mesa HasVK, RelWithDebInfo build. At 1920 × 1080 output and 33–44% internal resolution, a 40 FPS cap feels smooth most of the time. 60 FPS is possible in lighter areas, but heavier scenes can drop substantially. This is an informal gameplay report, not a benchmark.

## Known limitations

Some cutscenes are demanding. The transparency workaround uses alpha testing instead of true alpha-to-coverage. Other Haswell models, Windows, complete game progression, DLC and mods have not been fully tested. Clean-clone reproducibility is still pending.

This is a source-only experimental milestone. No game assets or verified prebuilt binary are included. Follow the [snapshot build instructions](https://github.com/guiroshix/UnleashedRecomp/tree/experimental/haswell-bounded-descriptors#first-playable-version). This independent fork was developed with ChatGPT assistance and tested locally by guiroshix. Thanks to the original Unleashed Recompiled team and Free Riders Recompiled for the foundation and inspiration.
