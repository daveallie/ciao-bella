DEVICE ?= fr165m
KEY ?= $(HOME)/.connectiq/developer_key.der
SDK_BIN := $(shell connect-iq-sdk-manager-cli sdk current-path --bin)
MONKEYC := $(SDK_BIN)/monkeyc
MONKEYDO := $(SDK_BIN)/monkeydo
JUNGLE := ciaobella.jungle

.PHONY: build test run live gallery shot package clean sim

build:
	@mkdir -p bin
	$(MONKEYC) -d $(DEVICE) -f $(JUNGLE) -o bin/ciaobella.prg -y $(KEY) -w

sim:
	@pgrep -f "ConnectIQ.app/Contents/MacOS/simulator" >/dev/null || { open "$(SDK_BIN)/ConnectIQ.app"; sleep 15; }

test: sim
	@mkdir -p bin
	$(MONKEYC) -d $(DEVICE) -f $(JUNGLE) -o bin/ciaobella-test.prg -y $(KEY) -w -t
	-$(MONKEYDO) bin/ciaobella-test.prg $(DEVICE) -t > bin/test.log 2>&1
	@grep -E 'FAIL|ERROR|PASSED|Ran ' bin/test.log
	@grep -q '^PASSED' bin/test.log

run: build sim
	@pkill -f monkeydo || true
	@nohup $(MONKEYDO) bin/ciaobella.prg $(DEVICE) > bin/run.log 2>&1 &
	@sleep 4

live: sim
	@mkdir -p bin
	$(MONKEYC) -d $(DEVICE) -f "$(JUNGLE);live.jungle" -o bin/ciaobella-live.prg -y $(KEY) -w
	@pkill -f monkeydo || true
	@nohup $(MONKEYDO) bin/ciaobella-live.prg $(DEVICE) > bin/run.log 2>&1 &
	@sleep 4

gallery: sim
	@mkdir -p bin
	$(MONKEYC) -d $(DEVICE) -f "$(JUNGLE);gallery.jungle" -o bin/ciaobella-gallery.prg -y $(KEY) -w
	@pkill -f monkeydo || true
	@nohup $(MONKEYDO) bin/ciaobella-gallery.prg $(DEVICE) > bin/run.log 2>&1 &
	@sleep 4

shot: sim
	@mkdir -p bin
	$(MONKEYC) -d $(DEVICE) -f "$(JUNGLE);shot.jungle" -o bin/ciaobella-shot.prg -y $(KEY) -w
	@pkill -f monkeydo || true
	@nohup $(MONKEYDO) bin/ciaobella-shot.prg $(DEVICE) > bin/run.log 2>&1 &
	@sleep 8
	tools/shot-mac.sh bin/shot.png

package:
	@mkdir -p bin
	$(MONKEYC) -e -r -f $(JUNGLE) -o bin/ciaobella.iq -y $(KEY) -w

clean:
	rm -rf bin
