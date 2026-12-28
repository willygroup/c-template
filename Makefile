# Project Settings
debug ?= 0
LLVM_VER ?= 14
NAME := program
SRC_DIR := src
BUILD_DIR := build
INCLUDE_DIR := include
TESTS_DIR := tests
BIN_DIR := bin

# Tools
CC := clang-$(LLVM_VER)
LINTER := clang-tidy-$(LLVM_VER)
FORMATTER := clang-format-$(LLVM_VER)

# Files
SRCS := $(wildcard $(SRC_DIR)/*.c)
OBJS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(SRCS))

# Flags
CFLAGS := -std=gnu17 -D_GNU_SOURCE -D__STDC_WANT_LIB_EXT1__ -I$(INCLUDE_DIR) -Wall -Wextra -pedantic
LDFLAGS := -lm

ifeq ($(debug), 1)
	CFLAGS += -g -O0
else
	CFLAGS += -Oz
endif

# Default Target
all: $(BIN_DIR)/$(NAME)

$(BIN_DIR)/$(NAME): $(OBJS) | dir
	$(CC) $(CFLAGS) $(OBJS) $(LDFLAGS) -o $@

# Compilazione incrementale dei file .c
$(BUILD_DIR)/%.o: %.c | dir
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

dir:
	@mkdir -p $(BUILD_DIR) $(BIN_DIR)

clean:
	rm -rf $(BUILD_DIR) $(BIN_DIR)

.PHONY: all dir clean
