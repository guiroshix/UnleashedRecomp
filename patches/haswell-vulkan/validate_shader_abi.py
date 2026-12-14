#!/usr/bin/env python3
"""Source-level guardrails for the opt-in HasVK fixed descriptor ABI."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
errors = []


def read(relative_path: str) -> str:
    path = ROOT / relative_path
    try:
        return path.read_text(encoding="utf-8")
    except OSError as exc:
        errors.append(f"{relative_path}: cannot read file ({exc})")
        return ""


def require(relative_path: str, snippet: str, description: str) -> None:
    content = read(relative_path)
    if snippet not in content:
        errors.append(f"{relative_path}: missing {description}")


copy_common = "UnleashedRecomp/gpu/shader/copy_common.hlsli"
copy_macro = "UNLEASHED_RECOMP_COPY_DESCRIPTOR_ARRAY_SIZE"
require(
    copy_common,
    f"#if defined(__spirv__) && defined(UNLEASHED_RECOMP_HASWELL_VULKAN)\n"
    f"#define {copy_macro} 16\n#else\n#define {copy_macro}\n#endif",
    "the Haswell-only 16-entry copy/resolve array-size macro",
)

copy_shaders = {
    "UnleashedRecomp/gpu/shader/copy_color_ps.hlsl": "Texture2D<float4>",
    "UnleashedRecomp/gpu/shader/copy_depth_ps.hlsl": "Texture2D<float>",
    "UnleashedRecomp/gpu/shader/resolve_msaa_color.hlsli": "Texture2DMS<float4, SAMPLE_COUNT>",
    "UnleashedRecomp/gpu/shader/resolve_msaa_depth.hlsli": "Texture2DMS<float, SAMPLE_COUNT>",
}
for path, resource_type in copy_shaders.items():
    content = read(path)
    descriptor_name = (
        "g_Texture2DMSDescriptorHeap" if "resolve_msaa" in path
        else "g_Texture2DDescriptorHeap"
    )
    expected_declaration = f"{resource_type} {descriptor_name}[{copy_macro}]"
    if expected_declaration not in content:
        errors.append(f"{path}: missing bounded declaration {expected_declaration}")
    if re.search(r"DescriptorHeap\s*\[\s*\]", content):
        errors.append(f"{path}: unbounded descriptor array remains in the helper shader")

imgui_path = "UnleashedRecomp/gpu/shader/imgui_common.hlsli"
imgui = read(imgui_path)
for declaration in (
    "g_Texture2DDescriptorHeap[16]",
    "g_SamplerDescriptorHeap[16]",
):
    if declaration not in imgui:
        errors.append(f"{imgui_path}: missing fixed declaration {declaration}")
if "g_Texture2DDescriptorHeap[]" not in imgui or "g_SamplerDescriptorHeap[]" not in imgui:
    errors.append(f"{imgui_path}: ordinary non-Haswell runtime-array path was not preserved")

xenos_patch_path = "patches/haswell-vulkan/xenos-bounded-descriptor-arrays.patch"
xenos_patch = read(xenos_patch_path)
for declaration in (
    "g_Texture2DDescriptorHeap[16]",
    "g_Texture3DDescriptorHeap[16]",
    "g_TextureCubeDescriptorHeap[16]",
    "g_SamplerDescriptorHeap[16]",
):
    if declaration not in xenos_patch:
        errors.append(f"{xenos_patch_path}: missing fixed declaration {declaration}")
for declaration in (
    "g_Texture2DDescriptorHeap[]",
    "g_Texture3DDescriptorHeap[]",
    "g_TextureCubeDescriptorHeap[]",
    "g_SamplerDescriptorHeap[]",
):
    if declaration not in xenos_patch:
        errors.append(f"{xenos_patch_path}: default runtime-array declaration was not preserved")

cmake_path = "UnleashedRecomp/CMakeLists.txt"
cmake = read(cmake_path)
if "-DUNLEASHED_RECOMP_HASWELL_VULKAN=1" not in cmake:
    errors.append(f"{cmake_path}: Haswell define is not passed to DXC")
if "-spirv -fvk-use-dx-layout ${HASWELL_VULKAN_SHADER_DEFINES}" not in cmake:
    errors.append(f"{cmake_path}: Haswell define is not included in the SPIR-V compile command")

apply_path = "cmake/ApplyHaswellVulkanPatches.cmake"
require(apply_path, "xenos-bounded-descriptor-arrays.patch", "the bounded Xenos shader patch application")

video_path = "UnleashedRecomp/gpu/video.cpp"
video = read(video_path)
for token in (
    "limits.maxDescriptorSetUniformBuffersDynamic < requiredDynamicUniformBuffers",
    "limits.maxPerStageDescriptorUniformBuffers < requiredPerStageUniformBuffers",
    "limits.maxUniformBufferRange < requiredUniformBufferRange",
    "physicalDeviceProperties.limits.minUniformBufferOffsetAlignment",
):
    if token not in video:
        errors.append(f"{video_path}: missing runtime UBO guard {token}")

if errors:
    print("Haswell shader ABI source checks failed:", file=sys.stderr)
    for error in errors:
        print(f" - {error}", file=sys.stderr)
    sys.exit(1)

print("Haswell shader ABI source checks passed.")
