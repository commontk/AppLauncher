###########################################################################
#
#  Library:   CTK
#
#  Copyright (c) Kitware Inc.
#
#  Licensed under the Apache License, Version 2.0 (the "License");
#  you may not use this file except in compliance with the License.
#  You may obtain a copy of the License at
#
#      http://www.commontk.org/LICENSE
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS,
#  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  See the License for the specific language governing permissions and
#  limitations under the License.
#
###########################################################################

#
# Depends on:
#  <SOURCE>/CMake/ctkMacroParseArguments.cmake
#

macro(ctkMacroBuildLib)
  set(prefix ${PROJECT_NAME})
  if(prefix STREQUAL "")
    message(SEND_ERROR "prefix should NOT be empty !")
  endif()
  set(options)
  set(oneValueArgs NAME EXPORT_DIRECTIVE LIBRARY_TYPE LABEL)
  set(multiValueArgs
    SRCS
    MOC_SRCS
    UI_FORMS
    INCLUDE_DIRECTORIES
    INSTALL_INCLUDE_DIRECTORIES
    TARGET_LIBRARIES
    RESOURCES
    )
  cmake_parse_arguments(${prefix} "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

  # Sanity checks
  if(NOT DEFINED ${prefix}_NAME)
    message(SEND_ERROR "NAME is mandatory")
  endif()
  if(NOT DEFINED ${prefix}_LIBRARY_TYPE)
    set(${prefix}_LIBRARY_TYPE "SHARED")
  endif()
  if(NOT DEFINED ${prefix}_LABEL)
    set(${prefix}_LABEL ${${prefix}_NAME})
  endif()
  if(NOT DEFINED ${prefix}_EXPORT_DIRECTIVE)
    if(${prefix}_LIBRARY_TYPE STREQUAL "SHARED")
      message(SEND_ERROR "EXPORT_DIRECTIVE is mandatory")
    endif()
  endif()

  # Define library name
  set(lib_name ${${prefix}_NAME})

  # --------------------------------------------------------------------------
  set(dynamicHeaders)
  if(DEFINED ${prefix}_EXPORT_DIRECTIVE)
    set(MY_LIBRARY_EXPORT_DIRECTIVE ${${prefix}_EXPORT_DIRECTIVE})
    set(MY_EXPORT_HEADER_PREFIX ${${prefix}_NAME})
    set(MY_LIBNAME ${lib_name})

    configure_file(
      ${CTKAppLauncher_SOURCE_DIR}/CTKAppLauncherExport.h.in
      ${CMAKE_CURRENT_BINARY_DIR}/${MY_EXPORT_HEADER_PREFIX}Export.h
      )
    set(dynamicHeaders
      "${dynamicHeaders};${CMAKE_CURRENT_BINARY_DIR}/${MY_EXPORT_HEADER_PREFIX}Export.h")
  endif()

  # Make sure variable are cleared
  set(${prefix}_MOC_CXX)
  set(${prefix}_UI_CXX)
  set(${prefix}_QRC_SRCS)

  # Wrap
  if(CTKAppLauncher_QT_VERSION VERSION_EQUAL "5")
    qt5_wrap_cpp(${prefix}_MOC_CXX ${${prefix}_MOC_SRCS})
    if(${prefix}_UI_FORMS)
      qt5_wrap_ui(${prefix}_UI_CXX ${${prefix}_UI_FORMS})
    endif()
    if(DEFINED ${prefix}_RESOURCES)
      qt5_add_resources(${prefix}_QRC_SRCS ${${prefix}_RESOURCES})
    endif()
  elseif(CTKAppLauncher_QT_VERSION VERSION_EQUAL "6")
    qt_wrap_cpp(${prefix}_MOC_CXX ${${prefix}_MOC_SRCS})
    if(${prefix}_UI_FORMS)
      qt_wrap_ui(${prefix}_UI_CXX ${${prefix}_UI_FORMS})
    endif()
    if(DEFINED ${prefix}_RESOURCES)
      qt_add_resources(${prefix}_QRC_SRCS ${${prefix}_RESOURCES})
    endif()
  else()
    message(FATAL_ERROR "Setting CTKAppLauncher_QT_VERSION to '${CTKAppLauncher_QT_VERSION}' is not supported")
  endif()

  source_group("Resources" FILES
    ${${prefix}_RESOURCES}
    ${${prefix}_UI_FORMS}
    )

  source_group("Generated" FILES
    ${${prefix}_QRC_SRCS}
    ${${prefix}_MOC_CXX}
    ${${prefix}_UI_CXX}
    )

  add_library(${lib_name} ${${prefix}_LIBRARY_TYPE}
    ${${prefix}_SRCS}
    ${${prefix}_MOC_CXX}
    ${${prefix}_UI_CXX}
    ${${prefix}_QRC_SRCS}
    )
  if(${prefix}_LIBRARY_TYPE STREQUAL "STATIC")
    target_compile_definitions(${lib_name} PUBLIC ${lib_name}_STATIC)
  endif()

  # Set labels associated with the target.
  set_target_properties(${lib_name} PROPERTIES LABELS ${${prefix}_LABEL})

  # Apply user-defined properties to the library target.
  if(CTK_LIBRARY_PROPERTIES AND ${prefix}_LIBRARY_TYPE STREQUAL "SHARED")
    set_target_properties(${lib_name} PROPERTIES ${CTK_LIBRARY_PROPERTIES})
  endif()

  set(my_libs
    ${${prefix}_TARGET_LIBRARIES}
    )
  target_link_libraries(${lib_name} PUBLIC
    ${my_libs}
    )
  foreach(_include_dir IN LISTS ${prefix}_INCLUDE_DIRECTORIES)
    target_include_directories(${lib_name} PUBLIC
      $<BUILD_INTERFACE:${_include_dir}>
      )
  endforeach()
  foreach(_include_dir IN LISTS ${prefix}_INSTALL_INCLUDE_DIRECTORIES)
    target_include_directories(${lib_name} PUBLIC
      $<INSTALL_INTERFACE:${_include_dir}>
      )
  endforeach()

  # Install headers
  if(CTKAppLauncher_INSTALL_LauncherLibrary)
    file(GLOB headers "${CMAKE_CURRENT_SOURCE_DIR}/*.h")
    install(
      FILES
        ${headers}
        ${dynamicHeaders}
      DESTINATION ${CTK_INSTALL_INCLUDE_DIR} COMPONENT Development
      )
  endif()

endmacro()
