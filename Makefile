EE_BIN = build/WHISPERING-MOUNTAIN.elf
EE_OBJS = build/main.o
EE_INCS = -Iinclude
EE_CFLAGS = -O2 -G0 -Wall -Wextra -std=c11 $(EE_INCS)
EE_LIBS = -lpad -lgskit -ldma

.PHONY: all clean
all: $(EE_BIN)

build:
	mkdir -p build

build/main.o: src/main.c | build
	$(EE_CC) $(EE_CFLAGS) -c $< -o $@

$(EE_BIN): $(EE_OBJS)
	$(EE_CC) $(EE_CFLAGS) $(EE_OBJS) -o $@ $(EE_LIBS)

clean:
	rm -rf build
