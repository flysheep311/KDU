CC = gcc
KES ?= v9
ifeq ($(KES),v8)
PROFILE = 12
else ifeq ($(KES),v9)
PROFILE = 14
else
$(error KES must be v8 or v9)
endif
CFLAGS = -Icompat -std=c99 -g -Wall -Wextra -Wno-unused-parameter -Wno-sign-compare -Wno-missing-field-initializers -Wno-unused-variable -Wno-unused-function -Wno-unused-but-set-variable -Wno-format-truncation -DPG_VERSION_NUM=$(PROFILE)
LZ4_LIBS := $(shell printf "int main(void){return 0;}" | $(CC) -x c - -llz4 -o /dev/null 2>/dev/null && echo -llz4 || echo -l:liblz4.so.1)
LDFLAGS = -lm -lz -ldl $(LZ4_LIBS) -lpthread
SOURCES = decode.c parray.c kdu.c pg_walgettx.c pg_xlogreader.c read.c stringinfo.c tools.c info.c dropscan_fs.c
EXECUTABLE = kdu
all: $(EXECUTABLE)
$(EXECUTABLE): $(SOURCES)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)
sanitize: CFLAGS += -fsanitize=address -fno-omit-frame-pointer
sanitize: LDFLAGS += -fsanitize=address
sanitize: $(EXECUTABLE)
clean:
	rm -rf $(EXECUTABLE)
	@echo "Clean complete"
.PHONY: clean all sanitize
