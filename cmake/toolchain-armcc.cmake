set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR arm)

# 交叉编译时不真正链接可执行文件，用静态库试探编译器即可。
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# ---------------------------------------------------------------------
# 工具链位置（对齐批处理脚本：ARM Compiler 5.06u7）
# ---------------------------------------------------------------------
set(_leangl_default_toolchain_dir
    "D:/IDE/Keil/Keil_V5/ARM/ARM_Compiler_5.06u7/Bin")

if(NOT LEANGL_ARM_TOOLCHAIN_DIR)
    if(DEFINED ENV{ARM_TOOLCHAIN_DIR} AND NOT "$ENV{ARM_TOOLCHAIN_DIR}" STREQUAL "")
        set(LEANGL_ARM_TOOLCHAIN_DIR "$ENV{ARM_TOOLCHAIN_DIR}")
    else()
        set(LEANGL_ARM_TOOLCHAIN_DIR "${_leangl_default_toolchain_dir}")
    endif()
endif()
set(LEANGL_ARM_TOOLCHAIN_DIR "${LEANGL_ARM_TOOLCHAIN_DIR}" CACHE PATH
    "ARM Compiler 5 (armcc) 工具链的 bin 目录")

if(CMAKE_HOST_WIN32)
    set(_leangl_toolchain_suffix ".exe")
else()
    set(_leangl_toolchain_suffix "")
endif()

# AC5 工具名：armcc / armcpp / armasm / armar / armlink / fromelf
set(CMAKE_C_COMPILER
    "${LEANGL_ARM_TOOLCHAIN_DIR}/armcc${_leangl_toolchain_suffix}")
set(CMAKE_CXX_COMPILER
    "${LEANGL_ARM_TOOLCHAIN_DIR}/armcpp${_leangl_toolchain_suffix}")
set(CMAKE_ASM_COMPILER
    "${LEANGL_ARM_TOOLCHAIN_DIR}/armasm${_leangl_toolchain_suffix}")

set(CMAKE_AR
    "${LEANGL_ARM_TOOLCHAIN_DIR}/armar${_leangl_toolchain_suffix}" CACHE FILEPATH "ARM archiver")
set(CMAKE_LINKER
    "${LEANGL_ARM_TOOLCHAIN_DIR}/armlink${_leangl_toolchain_suffix}" CACHE FILEPATH "ARM linker")
set(CMAKE_OBJCOPY
    "${LEANGL_ARM_TOOLCHAIN_DIR}/fromelf${_leangl_toolchain_suffix}" CACHE FILEPATH "ARM objcopy (fromelf)")
set(CMAKE_SIZE
    "${LEANGL_ARM_TOOLCHAIN_DIR}/fromelf${_leangl_toolchain_suffix}" CACHE FILEPATH "ARM size (fromelf)")

if(NOT EXISTS "${CMAKE_C_COMPILER}")
    message(FATAL_ERROR
        "找不到 armcc 编译器：${CMAKE_C_COMPILER}\n"
        "请用 -DLEANGL_ARM_TOOLCHAIN_DIR=<工具链 bin 目录> 指定，"
        "或设置环境变量 ARM_TOOLCHAIN_DIR。")
endif()

# ---------------------------------------------------------------------
# 目标架构与公共编译选项（对齐批处理：Cortex-M3 / --c99 / -O1）
#
# AC5 是传统 armcc 风格：--cpu / --apcs / --c99，不支持 -march/-mfpu 等 clang 标志。
# ---------------------------------------------------------------------
set(LEANGL_ARM_CPU "--cpu Cortex-M3" CACHE STRING "目标 CPU")

set(_leangl_arm_common_flags
    ${LEANGL_ARM_CPU}
    --apcs=interwork
    --c99
    -O1
    --split_sections
)

string(JOIN " " _leangl_arm_common_flags_str ${_leangl_arm_common_flags})

set(CMAKE_C_FLAGS_INIT   "${_leangl_arm_common_flags_str}")
set(CMAKE_CXX_FLAGS_INIT "${_leangl_arm_common_flags_str} --cpp --no_exceptions --no_rtti")
set(CMAKE_ASM_FLAGS_INIT "${LEANGL_ARM_CPU}")

# 批处理固定 -O1，这里也固定优化级别，只让 Debug 构建类型追加调试信息。
set(CMAKE_C_FLAGS_DEBUG          "-g" CACHE STRING "" FORCE)
set(CMAKE_C_FLAGS_RELEASE        "" CACHE STRING "" FORCE)
set(CMAKE_C_FLAGS_RELWITHDEBINFO "" CACHE STRING "" FORCE)
set(CMAKE_C_FLAGS_MINSIZEREL     "" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS_DEBUG          "-g" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS_RELEASE        "" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS_RELWITHDEBINFO "" CACHE STRING "" FORCE)
set(CMAKE_CXX_FLAGS_MINSIZEREL     "" CACHE STRING "" FORCE)

# ---------------------------------------------------------------------
# 查找规则：程序用主机工具，库/头文件只在目标根下找。
# ---------------------------------------------------------------------
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)