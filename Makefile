GSKIT ?= $(PS2DEV)/gsKit

EE_BIN = build/WHISPERING-MOUNTAIN.elf
EE_OBJS = src/main.o src/player_sprite.o src/scene_time.o
EE_LIBS = -lgskit -ldmakit -lpad
EE_INCS = -Iinclude -Ibuild/generated -I$(GSKIT)/include
EE_CFLAGS = -O2 -G0 -Wall -Wextra -std=c11
# gsKit and dmaKit are installed outside the default PS2SDK EE library path.
EE_LDFLAGS += -L$(GSKIT)/lib

.PHONY: all clean prepare-assets
all: prepare-assets $(EE_BIN)

prepare-assets:
	python3 tools/convert_player_sprite.py assets/characters/player_walk_4dir.png build/generated/player_sprite_data.h

src/main.o src/player_sprite.o: | prepare-assets

$(EE_BIN): | build

build:
	mkdir -p build

clean:
	rm -rf build $(EE_OBJS)

include $(PS2SDK)/samples/Makefile.pref
include $(PS2SDK)/samples/Makefile.eeglobal
