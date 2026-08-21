# UNIX Shell Makefile
# Learn make at: https://makefiletutorial.com/

CC      = cc
CFLAGS  = -Wall -Wextra -g -Isrc
LDFLAGS =

# Shell binary name
TARGET  = mysh

# Phase 3–4: single file
# Phase 5+: uncomment the multi-file sources below and comment out SINGLE_SRC
SINGLE_SRC = src/main.c

# Phase 5+ multi-file layout (uncomment when you split your shell):
# SRCS = src/main.c src/parser.c src/exec.c src/builtins.c

# Auto-detect which layout to use
ifneq ($(wildcard src/parser.c),)
  SRCS = src/main.c src/parser.c src/exec.c src/builtins.c
else
  SRCS = $(SINGLE_SRC)
endif

OBJS = $(SRCS:.c=.o)

# --- Targets ---

.PHONY: all debug release clean help

all: release

release: CFLAGS += -O2
release: $(TARGET)

debug: CFLAGS += -fsanitize=address -fno-omit-frame-pointer
debug: LDFLAGS += -fsanitize=address
debug: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

src/%.o: src/%.c
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f $(TARGET) $(OBJS)

help:
	@echo "Targets:"
	@echo "  make          Build release binary (./mysh)"
	@echo "  make debug    Build with AddressSanitizer"
	@echo "  make clean    Remove build artifacts"
	@echo ""
	@echo "Run your shell:  ./mysh"
	@echo "Verify setup:    ./scripts/check-env.sh"
	@echo "Run tests:       ./scripts/run-tests.sh  (Phase 8+)"
