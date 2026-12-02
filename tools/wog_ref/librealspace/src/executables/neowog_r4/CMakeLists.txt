# neowog_r4 : Wings of Glory sur R4nkine (l'écran, le VGA et le chargement de r4game) ; pour l'instant le chargement
# des archives (WOGAssetManager).
add_executable(neowog_r4 main.cpp)
target_include_directories(neowog_r4 PRIVATE ${SC_INCLUDES} ${CMAKE_SOURCE_DIR}/src ${SDL2_INCLUDE_DIRS} ${OPENGL_INCLUDE_DIR})
target_link_libraries(neowog_r4 PRIVATE r4game wings_of_glory strike_commander engine realspace commons ${SDL2_LIBRARIES} imgui::imgui ${OPENGL_LIBRARIES})
if(APPLE AND CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64")
    target_link_options(neowog_r4 PRIVATE "-Wl,-no_fixup_chains")
endif()
