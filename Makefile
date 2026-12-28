GSKIT ?= $(PS2DEV)/gsKit

EE_BIN = build/WHISPERING-MOUNTAIN.elf
EE_OBJS = src/main.o
EE_LIBS = -lgskit -ldmakit -lpad
EE_INCS = -Iinclude -I$(GSKIT)/include
EE_CFLAGS = -O2 -G0 -Wall -Wextra -std=c11
# gsKit and dmaKit are installed outside the default PS2SDK EE library path.
EE_LDFLAGS += -L$(GSKIT)/lib

.PHONY: all clean
all: $(EE_BIN)

$(EE_BIN): | build

build:
	mkdir -p build

clean:
	rm -rf build $(EE_OBJS)

include $(PS2SDK)/samples/Makefile.pref
include $(PS2SDK)/samples/Makefile.eeglobal
