# Makefile for spool-holder
# Generates all STL variants for the filament spool holder.

OPENSCAD ?= openscad

ifeq ($(shell command -v $(OPENSCAD) 2>/dev/null),)
  OPENSCAD := $(firstword $(wildcard /Applications/OpenSCAD*.app/Contents/MacOS/OpenSCAD))
  ifeq ($(OPENSCAD),)
    $(error OpenSCAD not found. Set OPENSCAD=<path> or install with: brew install openscad)
  endif
endif

STL_DIR := stl

# Parametric variants from designs/axle.scad (width via -D override)
STLS := \
	$(STL_DIR)/axle_1kg.stl \
	$(STL_DIR)/axle_200g.stl

# Standalone models
STLS += \
	$(STL_DIR)/axle_1kg_light.stl \
	$(STL_DIR)/axle_1kg_light_v2.stl \
	$(STL_DIR)/axle_pin.stl \
	$(STL_DIR)/axle_test.stl

# Parametric variants from designs/triangle.scad / designs/clamp.scad
STLS += \
	$(STL_DIR)/clamp_izquierda.stl \
	$(STL_DIR)/clamp_derecha.stl \
	$(STL_DIR)/triangle_8.2.stl \
	$(STL_DIR)/triangle_8.5.stl

# Integrated one-piece support (triangle + two clamps, open-top U-slot,
# M3 rod-lock both sides). Single variant: print twice.
STLS += \
	$(STL_DIR)/triangle_clamp.stl

# CoPrint KCM 8-color bar mount: 2 clamp arms + 3 joiner segments (2 blocks).
STLS += \
	$(STL_DIR)/coprint_bar_arm_izquierda.stl \
	$(STL_DIR)/coprint_bar_arm_derecha.stl \
	$(STL_DIR)/coprint_joiner_left.stl \
	$(STL_DIR)/coprint_joiner_middle.stl \
	$(STL_DIR)/coprint_joiner_right.stl

.PHONY: all clean

all: $(STLS)

$(STL_DIR)/axle_1kg.stl: designs/axle.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'width=76' "$<"

$(STL_DIR)/axle_200g.stl: designs/axle.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'width=48' "$<"

$(STL_DIR)/axle_1kg_light.stl: designs/axle_1kg_light.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" "$<"

$(STL_DIR)/axle_1kg_light_v2.stl: designs/axle_1kg_light_v2.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" "$<"

$(STL_DIR)/axle_pin.stl: designs/axle_pin.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" "$<"

$(STL_DIR)/axle_test.stl: designs/axle_test.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" "$<"

$(STL_DIR)/clamp_izquierda.stl: designs/clamp.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado_tuerca="izquierda"' "$<"

$(STL_DIR)/clamp_derecha.stl: designs/clamp.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado_tuerca="derecha"' "$<"

$(STL_DIR)/triangle_8.2.stl: designs/triangle.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado="fijo"' "$<"

$(STL_DIR)/triangle_8.5.stl: designs/triangle.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado="libre"' "$<"

$(STL_DIR)/triangle_clamp.stl: designs/triangle_clamp.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" "$<"

$(STL_DIR)/coprint_bar_arm_izquierda.stl: designs/coprint_bar_arm.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado_tuerca="izquierda"' "$<"

$(STL_DIR)/coprint_bar_arm_derecha.stl: designs/coprint_bar_arm.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'lado_tuerca="derecha"' "$<"

$(STL_DIR)/coprint_joiner_left.stl: designs/coprint_joiner.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'segment="left"' "$<"

$(STL_DIR)/coprint_joiner_middle.stl: designs/coprint_joiner.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'segment="middle"' "$<"

$(STL_DIR)/coprint_joiner_right.stl: designs/coprint_joiner.scad
	@mkdir -p $(STL_DIR)
	$(OPENSCAD) -o "$@" -D 'segment="right"' "$<"

clean:
	rm -rf $(STL_DIR) dist/
