# Unleashed Recompiled – Haswell Edition

An experimental, independent fork of [Unleashed Recompiled](https://github.com/hedge-dev/UnleashedRecomp) focused on getting Sonic Unleashed running on older Intel integrated graphics under Linux, specifically Haswell and Mesa's HasVK driver.

**First playable snapshot: [haswell-v0.1.0-playable](https://github.com/guiroshix/UnleashedRecomp/tree/haswell-v0.1.0-playable).** [Release notes](docs/HASWELL-RELEASE.md) · [Original project documentation](docs/UPSTREAM-README.md)

## Why I made this

I wanted to play Sonic Unleashed on my old i5-4570 PC, but the original port wouldn't even initialize Vulkan on its Intel HD 4600. I kept wondering whether the GPU was really too weak to run the game, or whether it just lacked some of the features the renderer expected.

So I used ChatGPT to help me read the source code, investigate the missing Vulkan features, write patches and troubleshoot the build. I compiled and tested the changes on my actual PC, reported the problems, and we kept iterating. At first it was just about getting a frame on screen. Eventually it became a genuinely playable game.

It's not a miracle performance patch, and I'm not claiming every Haswell GPU can run it perfectly. I just wanted to see what this old hardware could actually do instead of giving up at the Vulkan initialization error.

This fork uses AI-assisted development. The original Unleashed Recompiled project has its own no-AI contribution policy, which I respect. These changes are independent and are not endorsed by the upstream team.

## What works so far?

| Feature | Status |
| --- | --- |
| Native Linux Vulkan rendering on HD 4600 | Tested |
| Title screen, menus and gameplay | Working in local tests |
| Menu images and textures | Fixed |
| Transparency artifacts | Worked around with optional alpha-testing fallback |
| 40 FPS gameplay | Generally smooth at reduced resolution, with occasional drops |
| 60 FPS gameplay | Reached in some lighter areas, not sustained everywhere |
| Cutscenes | Working in tested scenes; some maps cause substantial FPS drops |
| Full game completion, all stages, DLC and mods | Not fully tested |
| HD 4200/4400/5000, Iris 5100/5200 and other GPUs | Untested |
| Windows, other Vulkan drivers and other Mesa versions | Untested |

The transparency workaround is **not** a full implementation of alpha-to-coverage. It substitutes alpha testing while retaining ordinary MSAA. Other graphical issues may still exist.

## Performance on my PC

| Hardware / setting | Tested configuration |
| --- | --- |
| CPU | Intel Core i5-4570 |
| GPU | Intel HD Graphics 4600 (Haswell GT2), PCI ID 0x0412 |
| RAM | 8 GB DDR3 |
| System | Linux Mint, Mesa HasVK |
| Build | RelWithDebInfo |
| Display resolution | 1920 × 1080, fullscreen |
| Internal resolution scale | 33–44% recommended; 48% also tested |
| Frame-rate cap | 40 FPS recommended; 60 FPS tested |

At 33–44% internal resolution (roughly 634 × 356 to 845 × 475), the game feels quite smooth with the 40 FPS cap on my machine. At 48% (about 922 × 518), it is still playable, but more demanding. With a 60 FPS cap, lighter areas can reach 60, while heavier areas and some cutscenes drop significantly. I observed around 4 GB of system RAM in use much of the time, varying during gameplay.

These are personal gameplay observations, not a controlled benchmark or minimum system requirements. No average FPS or 1% lows have been measured. The GPU appears to be the main bottleneck, but that has not been confirmed by profiling.

## How it works

The HasVK driver lacks some features expected by the original renderer. Rather than pretending those features are supported, this fork adapts the Vulkan rendering path:

- Replace buffer device addresses for shader constants with aligned dynamic uniform buffers.
- Replace unbounded bindless heaps with fixed descriptor arrays matching the game's 16 guest texture and sampler slots.
- Cache descriptor sets, avoid redundant updates and bindings, and use static shader indices where the slot is known.
- Adapt ImGui, texture copies, MSAA resolve and gamma correction to the bounded descriptor layout.
- Correct shader compilation and constant-buffer layout issues in XenosRecomp.
- Offer an optional alpha-testing fallback for transparency artifacts.

The original work comes from [hedge-dev/UnleashedRecomp](https://github.com/hedge-dev/UnleashedRecomp), [XenonRecomp](https://github.com/hedge-dev/XenonRecomp), [XenosRecomp](https://github.com/hedge-dev/XenosRecomp) and the renderer's pinned Plume dependency. [Free Riders Recompiled](https://github.com/YuutaTsubasa/Free-Riders-Recompiled) was an important reference for the Haswell compatibility strategy, especially the Plume workaround. The implementation here adapts those ideas to Unleashed's own renderer and shader ABI.

See [the original bounded-descriptor design notes](patches/haswell-vulkan/BOUNDED-DESCRIPTORS.md) for the technical background. Those notes describe an earlier development checkpoint, not the current test status.

## First playable version

The [first playable tag](https://github.com/guiroshix/UnleashedRecomp/tree/haswell-v0.1.0-playable) preserves the tested source and local submodule patches. It is a source snapshot, not a verified downloadable Linux binary. A fresh-clone reproduction has not yet been independently verified.

To build it, start with the upstream [build instructions](docs/UPSTREAM-README.md#building) and your own legally obtained game files, then use the snapshot:

```sh
git clone --recurse-submodules --branch haswell-v0.1.0-playable https://github.com/guiroshix/UnleashedRecomp.git
cd UnleashedRecomp
bash patches/haswell-vulkan/playable/restore.sh
cmake --preset linux-relwithdebinfo -DUNLEASHED_RECOMP_HASWELL_VULKAN=ON -DSDL2MIXER_VORBIS=VORBISFILE
cmake --build out/build/linux-relwithdebinfo --target UnleashedRecomp -j2
```

Run from the executable directory, after providing the required game assets:

```sh
cd out/build/linux-relwithdebinfo/UnleashedRecomp
HASWELL_ALPHA_TEST_FALLBACK=1 ./UnleashedRecomp
```

The fallback is optional. For performance testing, leave Vulkan validation disabled. Start at 40 FPS and a low internal resolution scale, then increase settings to taste.

## What's next?

For now, the goal is to preserve a working version. Testing other Haswell GPUs, reproducing a clean build, checking more stages and fixing remaining rendering issues would be useful next steps. If you try it, please include your GPU, CPU, RAM, Mesa version, resolution scale and FPS settings in your report.

## Credits and game files

All credit for the original PC port goes to the Unleashed Recompiled team and its contributors. Thanks also to the Free Riders Recompiled and Mesa developers. See the [original README](docs/UPSTREAM-README.md#credits) for upstream credits and the repository's existing license.

This fork does not include game assets. You need your own legally acquired Xbox 360 copy of Sonic Unleashed and the required files described in the original documentation. This is an unofficial community project, not affiliated with SEGA or the upstream team.
