# First playable Haswell snapshot

From a fresh recursive clone, run `bash patches/haswell-vulkan/playable/restore.sh` before configuring with `cmake --preset linux-relwithdebinfo -DUNLEASHED_RECOMP_HASWELL_VULKAN=ON -DSDL2MIXER_VORBIS=VORBISFILE`. Supply your own required private game assets. For transparency artifacts, launch with `HASWELL_ALPHA_TEST_FALLBACK=1` (alpha testing, not true alpha-to-coverage).
