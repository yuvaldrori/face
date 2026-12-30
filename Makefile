# Garmin Connect IQ Makefile for face
SDK_HOME ?= $(HOME)/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.3.1-2026-12-07-7ab200325
MONKEYC = $(SDK_HOME)/bin/monkeyc
MONKEYDO = $(SDK_HOME)/bin/monkeydo
SIMULATOR = $(SDK_HOME)/bin/simulator
DEVELOPER_KEY ?= $(HOME)/developer_key
DEVICE = fenix8solar47mm
JUNGLE = monkey.jungle
DEBUG_JUNGLE = debug.jungle
LAYOUT_GEN = source/layoutGenerated.mc
WEATHER_GEN = source/weatherGenerated.mc

# Output names
DEBUG_PRG = bin/face-debug.prg
ALIGN_PRG = bin/face-debug-align.prg
PROFILE_PRG = bin/face-profile.prg
RELEASE_PRG = bin/face-release.prg
TEST_PRG = bin/face-test.prg

# Build flags
COMMON_FLAGS = -d $(DEVICE) -y $(DEVELOPER_KEY) -w -l 3 --no-gen-styles

.PHONY: help all debug release debug-align profile run-profile heap-check clean run simulator ensure-sim test check-sim wait-sim generate run-align

all: debug

help:
	@echo "Fenix 8 Solar MIP Watch Face - Build System"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Primary Targets:"
	@echo "  debug         Build debug PRG (default)"
	@echo "  release       Build release PRG (optimized)"
	@echo "  run           Build and run debug PRG in simulator"
	@echo "  test          Build and run unit tests"
	@echo "  clean         Remove build artifacts and generated layout"
	@echo ""
	@echo "Development & Debugging:"
	@echo "  generate      Regenerate layout and weather constants"
	@echo "  debug-align   Build with alignment overlay enabled"
	@echo "  run-align     Run with alignment overlay enabled"
	@echo "  profile       Build for performance profiling (-k flag)"
	@echo "  run-profile   Run with profiling enabled"
	@echo "  heap-check    Run debug build with memory logging"
	@echo ""
	@echo "Simulator Utilities:"
	@echo "  simulator     Start the Garmin simulator"
	@echo "  check-sim     Check if simulator process is running"
	@echo "  wait-sim      Wait for simulator to be ready on port 1234"

# Generate layout when script changes; weatherGenerated.mc is committed for offline CI builds
# and regenerated explicitly via `make generate` (or automatically if missing).
$(LAYOUT_GEN): scripts/generate_layout.sh
	@./scripts/generate_layout.sh 260 260

$(WEATHER_GEN): | $(LAYOUT_GEN)
	@./scripts/generate_weather.sh "$(SDK_HOME)" "$(DEVICE)"

generate:
	@./scripts/generate_layout.sh 260 260
	@./scripts/generate_weather.sh "$(SDK_HOME)" "$(DEVICE)"

debug: $(LAYOUT_GEN) $(WEATHER_GEN)
	@mkdir -p bin
	$(MONKEYC) $(COMMON_FLAGS) -f $(JUNGLE) -g -o $(DEBUG_PRG)

release: $(LAYOUT_GEN) $(WEATHER_GEN)
	@mkdir -p bin
	$(MONKEYC) $(COMMON_FLAGS) -f $(JUNGLE) -r -O 3p -o $(RELEASE_PRG)

# Debug with alignment overlay
debug-align: $(LAYOUT_GEN) $(WEATHER_GEN)
	@mkdir -p bin
	$(MONKEYC) $(COMMON_FLAGS) -f $(DEBUG_JUNGLE) -g -o $(ALIGN_PRG)

run-align: debug-align ensure-sim
	"$(MONKEYDO)" $(ALIGN_PRG) $(DEVICE)

# Profile build (enables -k flag)
profile: $(LAYOUT_GEN) $(WEATHER_GEN)
	@mkdir -p bin
	$(MONKEYC) $(COMMON_FLAGS) -f $(JUNGLE) -g -k -o $(PROFILE_PRG)

run-profile: profile ensure-sim
	"$(MONKEYDO)" $(PROFILE_PRG) $(DEVICE)

clean:
	rm -rf bin/*.prg bin/*.debug.xml bin/*.json bin/gen bin/internal-mir bin/external-mir
	rm -f $(LAYOUT_GEN)

simulator:
	@echo "Starting simulator..."
	@nohup $(SIMULATOR) > /dev/null 2>&1 &
	@$(MAKE) wait-sim

ensure-sim:
	@ss -tuln | grep -q ":1234 " || (echo "Simulator not ready. Starting/Waiting..." && $(MAKE) simulator)

check-sim:
	@pgrep -f "$(SIMULATOR)" > /dev/null && echo "Simulator process is running." || echo "Simulator process is NOT running."

wait-sim:
	@echo "Waiting for simulator to listen on port 1234..."
	@for i in $$(seq 1 30); do \
		if ss -tuln | grep -q ":1234 "; then \
			echo "Simulator is ready."; \
			exit 0; \
		fi; \
		sleep 1; \
	done; \
	echo "Timeout waiting for simulator."; exit 1

run: debug ensure-sim
	"$(MONKEYDO)" $(DEBUG_PRG) $(DEVICE)

test: $(LAYOUT_GEN) $(WEATHER_GEN) ensure-sim
	@mkdir -p bin
	$(MONKEYC) $(COMMON_FLAGS) -f $(JUNGLE) -t -o $(TEST_PRG)
	@./scripts/test_robust.sh $(TEST_PRG) $(DEVICE) "$(MONKEYDO)"

# Memory profiling (debug build logs heap stats in onLayout)
heap-check: run
