# Applies the reversible Plume patch series for the experimental Haswell path.
# The patches are pinned to the Plume gitlink in this repository:
# 11926860e878e68626ea99ec88562ce2b8badc4f

if (NOT UNLEASHED_RECOMP_HASWELL_VULKAN)
    return()
endif()

if (NOT CMAKE_SYSTEM_NAME STREQUAL "Linux")
    message(FATAL_ERROR "UNLEASHED_RECOMP_HASWELL_VULKAN is an experimental Linux-only path.")
endif()

find_package(Git REQUIRED)

set(_plume_dir "${UNLEASHED_RECOMP_THIRDPARTY_ROOT}/plume")
set(_patch_dir "${CMAKE_SOURCE_DIR}/patches/haswell-vulkan")

execute_process(
    COMMAND "${GIT_EXECUTABLE}" rev-parse HEAD
    WORKING_DIRECTORY "${_plume_dir}"
    RESULT_VARIABLE _plume_git_result
    OUTPUT_VARIABLE _plume_head
    ERROR_VARIABLE _plume_git_error
    OUTPUT_STRIP_TRAILING_WHITESPACE
)
if (NOT _plume_git_result EQUAL 0)
    message(FATAL_ERROR "Cannot read the Plume submodule revision: ${_plume_git_error}")
endif()
if (NOT _plume_head STREQUAL "11926860e878e68626ea99ec88562ce2b8badc4f")
    message(FATAL_ERROR
        "Haswell Vulkan patches target Plume 11926860e878e68626ea99ec88562ce2b8badc4f, "
        "but the checked-out submodule is ${_plume_head}.")
endif()

function(_apply_haswell_patch relative_file marker patch_name)
    file(READ "${_plume_dir}/${relative_file}" _source)
    string(FIND "${_source}" "${marker}" _marker_position)

    if (NOT _marker_position EQUAL -1)
        message(STATUS "Haswell Vulkan: Plume patch already present: ${patch_name}")
        return()
    endif()

    set(_patch "${_patch_dir}/${patch_name}")
    execute_process(
        COMMAND "${GIT_EXECUTABLE}" apply --check "${_patch}"
        WORKING_DIRECTORY "${_plume_dir}"
        RESULT_VARIABLE _check_result
        OUTPUT_VARIABLE _check_stdout
        ERROR_VARIABLE _check_stderr
    )
    if (NOT _check_result EQUAL 0)
        message(FATAL_ERROR
            "Could not apply ${patch_name} to the pinned Plume submodule. "
            "The submodule may be at the wrong commit or contain local changes.\n"
            "${_check_stdout}\n${_check_stderr}")
    endif()

    execute_process(
        COMMAND "${GIT_EXECUTABLE}" apply "${_patch}"
        WORKING_DIRECTORY "${_plume_dir}"
        RESULT_VARIABLE _apply_result
        OUTPUT_VARIABLE _apply_stdout
        ERROR_VARIABLE _apply_stderr
    )
    if (NOT _apply_result EQUAL 0)
        message(FATAL_ERROR
            "Applying ${patch_name} failed.\n${_apply_stdout}\n${_apply_stderr}")
    endif()

    message(STATUS "Haswell Vulkan: applied Plume patch: ${patch_name}")
endfunction()

_apply_haswell_patch("plume_vulkan.cpp" "mirrorClampToEdgeSupported" "plume-optional-extensions.patch")
_apply_haswell_patch("plume_vulkan.h" "bufferDeviceAddressEntryPoint" "plume-buffer-device-address-khr.patch")
_apply_haswell_patch("plume_render_interface_types.h" "DYNAMIC_CONSTANT_BUFFER" "plume-dynamic-constant-buffers.patch")
_apply_haswell_patch("plume_vulkan.h" "disableDescriptorIndexing" "plume-descriptor-indexing-test-switch.patch")
_apply_haswell_patch("plume_vulkan.h" "disableBufferDeviceAddress" "plume-optional-scalar-layout-device-address.patch")
_apply_haswell_patch("plume_vulkan.cpp" "if (!device->capabilities.bufferDeviceAddress)" "plume-safe-no-bda-call.patch")
