ifeq ($(OS),Windows_NT)
    HOST := win
else
    HOST := $(if $(filter Darwin,$(shell uname -s)),mac,linux)
endif

PLATFORM ?= $(HOST)

ifeq ($(origin CC),default)
    CC := gcc
endif

ifeq ($(OS),Windows_NT)
    ifeq ($(origin CMD_SHELL),undefined)
        ifeq ($(MSYSTEM),)
            CMD_SHELL := 1
        endif
    endif
endif

ifdef CMD_SHELL
    SHELL := cmd.exe
    winpath = $(subst /,\,$(patsubst %/,%,$1))
    MKDIR = if not exist "$(call winpath,$1)" mkdir "$(call winpath,$1)"
    RMDIR = if exist "$(call winpath,$1)" rmdir /s /q "$(call winpath,$1)"
    RUN = $(call winpath,$1)
else
    MKDIR = mkdir -p $1
    RMDIR = rm -rf $1
    RUN = ./$1
endif

LDLIBS := -lm
EXE :=

ifeq ($(PLATFORM),win)
    EXE := .exe
    LDFLAGS += -static
    LDLIBS += -lshlwapi
endif

SRC_DIR   := src
TEST_DIR  := tests
BUILD_DIR := build/$(PLATFORM)
OBJ_DIR   := obj/$(PLATFORM)

CCFLAGS := -g -O2 -Wall -Wextra -Werror -std=gnu11 -Iinclude -MMD -MP

rwildcard = $(foreach d,$(wildcard $1*),$(call rwildcard,$d/,$2) $(filter $(subst *,%,$2),$d))

# Library (everything in src/, except a stray main.c)
SOURCES     := $(call rwildcard,$(SRC_DIR)/,*.c)
OBJECTS     := $(SOURCES:$(SRC_DIR)/%.c=$(OBJ_DIR)/%.o)
LIB_OBJECTS := $(filter-out $(OBJ_DIR)/main.o,$(OBJECTS))
LIB_FILE    := $(BUILD_DIR)/libasscore.a

# Test program (everything in tests/, includes the test main)
TEST_SRC    := $(call rwildcard,$(TEST_DIR)/,*.c)
TEST_OBJ    := $(TEST_SRC:$(TEST_DIR)/%.c=$(OBJ_DIR)/tests/%.o)
TEST_TARGET := $(BUILD_DIR)/test$(EXE)

DEPS := $(OBJECTS:.o=.d) $(TEST_OBJ:.o=.d)

AR ?= ar

.PHONY: all lib test clean vars

all: lib

lib: $(LIB_FILE)

$(LIB_FILE): $(LIB_OBJECTS)
	@$(call MKDIR,$(dir $@))
	$(AR) rcs $@ $(LIB_OBJECTS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@$(call MKDIR,$(dir $@))
	$(CC) $(CCFLAGS) -c $< -o $@

$(OBJ_DIR)/tests/%.o: $(TEST_DIR)/%.c
	@$(call MKDIR,$(dir $@))
	$(CC) $(CCFLAGS) -c $< -o $@

$(TEST_TARGET): $(TEST_OBJ) $(LIB_FILE)
	@$(call MKDIR,$(dir $@))
	$(CC) $(TEST_OBJ) $(LIB_FILE) $(LDFLAGS) $(LDLIBS) -o $@

test: $(TEST_TARGET)
	$(call RUN,$(TEST_TARGET))

vars:
	@echo Platform: $(PLATFORM) (host: $(HOST))
	@echo Lib objects: $(LIB_OBJECTS)
	@echo Test objects: $(TEST_OBJ)

clean:
	-$(call RMDIR,build)
	-$(call RMDIR,obj)

-include $(DEPS)
