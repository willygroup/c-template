# Project Settings
debug ?= 0
LLVM_VER ?=
SUFFIX := $(if $(LLVM_VER),-$(LLVM_VER),)

NAME := program
SRC_DIR := src
BUILD_DIR := build
INCLUDE_DIR := include
TESTS_DIR := tests
BIN_DIR := bin

# Tools
CC := clang$(SUFFIX)
LINTER := clang-tidy$(SUFFIX)
FORMATTER := clang-format$(SUFFIX)

# Files
SRCS := $(wildcard $(SRC_DIR)/*.c)
HDRS := $(wildcard $(INCLUDE_DIR)/*.h)
TEST_SRCS := $(wildcard $(TESTS_DIR)/*.c)
ALL_FILES := $(SRCS) $(HDRS) $(TEST_SRCS)

OBJS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(SRCS))
TEST_OBJS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(TEST_SRCS))
APP_TEST_OBJS := $(filter-out $(BUILD_DIR)/$(SRC_DIR)/main.o,$(OBJS))
DEPS := $(OBJS:.o=.d) $(TEST_OBJS:.o=.d)

# Flags
CFLAGS := -std=gnu17 -D_GNU_SOURCE -D__STDC_WANT_LIB_EXT1__ -I$(INCLUDE_DIR) -Wall -Wextra -pedantic -MMD -MP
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

$(BUILD_DIR)/%.o: %.c | dir
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

test: $(TEST_OBJS) $(APP_TEST_OBJS) | dir
	$(CC) $(CFLAGS) $(TEST_OBJS) $(APP_TEST_OBJS) $(LDFLAGS) -lcunit -o $(BIN_DIR)/$(NAME)_test
	./$(BIN_DIR)/$(NAME)_test

memcheck:
	$(MAKE) clean
	$(MAKE) debug=1 all test
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./$(BIN_DIR)/$(NAME)
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1 ./$(BIN_DIR)/$(NAME)_test

format:
	$(FORMATTER) -style=file -i $(ALL_FILES)

lint:
	$(LINTER) --config-file=.clang-tidy $(SRCS) $(TEST_SRCS) -- $(CFLAGS)

qa: format lint

bear: clean
	bear -- $(MAKE) all test

setup:
	sudo apt update
	sudo apt install -y build-essential clang clang-format clang-tidy valgrind bear libcunit1-dev

dir:
	@mkdir -p $(BUILD_DIR) $(BIN_DIR)

clean:
	rm -rf $(BUILD_DIR) $(BIN_DIR)

-include $(DEPS)

.PHONY: all test memcheck format lint qa bear setup dir clean
