# Built-in package declarations. cabbird_add_plugin owns staging and installation.

set(CABBIRD_PLUGIN_ROOT "${CMAKE_CURRENT_BINARY_DIR}/package")
include("${CMAKE_CURRENT_LIST_DIR}/RemoveRetiredPluginPackages.cmake")
unset(CABBIRD_PLUGIN_ROOT)

if(CABBIRD_BUILD_BUILTIN_PLUGINS)
    set(CABBIRD_PLUGIN_INSTALL_ROOT "SpecialKiboMarkers/plugins")
    cabbird_add_plugin(SpecialKiboMarkers
        SOURCES plugins/SpecialKiboMarkers/plugin.cpp plugins/SpecialKiboMarkers/map_scan.cpp
        MANIFEST plugins/SpecialKiboMarkers/manifest.json
        PACKAGE_NAME SpecialKiboMarkers)
    target_link_libraries(SpecialKiboMarkers PRIVATE nlohmann_json::nlohmann_json)
endif()

get_property(CABBIRD_BUILTIN_PLUGIN_TARGETS GLOBAL PROPERTY CABBIRD_RELEASE_PLUGIN_TARGETS)
if(TARGET cabbird_platform_preview)
    add_custom_target(cabbird_preview_retired_packages
        COMMAND "${CMAKE_COMMAND}"
            "-DCABBIRD_PLUGIN_ROOT=$<TARGET_FILE_DIR:cabbird_platform_preview>/SpecialKiboMarkers/plugins"
            -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/RemoveRetiredPluginPackages.cmake"
        VERBATIM)
    add_dependencies(cabbird_platform_preview cabbird_preview_retired_packages)
    foreach(cabbird_plugin_target IN LISTS CABBIRD_BUILTIN_PLUGIN_TARGETS)
        get_target_property(cabbird_package_name ${cabbird_plugin_target} CABBIRD_PACKAGE_NAME)
        get_target_property(cabbird_manifest ${cabbird_plugin_target} CABBIRD_PACKAGE_MANIFEST)
        get_filename_component(cabbird_package_source "${cabbird_manifest}" DIRECTORY)
        set(cabbird_preview_package "$<TARGET_FILE_DIR:cabbird_platform_preview>/SpecialKiboMarkers/plugins/${cabbird_package_name}")
        add_custom_target(${cabbird_plugin_target}_preview_package
            COMMAND "${CMAKE_COMMAND}"
                "-DCABBIRD_PACKAGE_SOURCE=${cabbird_package_source}"
                "-DCABBIRD_PACKAGE_MANIFEST=${cabbird_manifest}"
                "-DCABBIRD_PACKAGE_DIRECTORY=${cabbird_preview_package}"
                -P "${CMAKE_CURRENT_SOURCE_DIR}/cmake/sdk/SyncPluginPackage.cmake"
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                "$<TARGET_FILE:${cabbird_plugin_target}>" "${cabbird_preview_package}/plugin.dll"
            DEPENDS ${cabbird_plugin_target}
            VERBATIM)
        add_dependencies(cabbird_platform_preview ${cabbird_plugin_target}_preview_package)
    endforeach()
endif()
