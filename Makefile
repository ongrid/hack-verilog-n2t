# Top-Level Makefile for Hack Computer Project
# Find all subdirectories containing Makefiles
rwildcard = $(foreach d,$(wildcard $1*),$(call rwildcard,$d/,$2) $(filter $(subst *,%,$2),$d))
SUBDIR_MAKEFILES := $(call rwildcard,rtl/,*/Makefile)
SUBDIRS := $(patsubst %/Makefile,%,$(SUBDIR_MAKEFILES))

# Colors for output
GREEN  := \033[0;32m
RED    := \033[0;31m
YELLOW := \033[0;33m
NC     := \033[0m

# Default target: run all simulations
.PHONY: all
all: sim

.PHONY: check
check: lint sim

# Run all testbenches
.PHONY: sim
sim:
	@echo "$(YELLOW)========================================$(NC)"
	@echo "$(YELLOW)Running all testbenches$(NC)"
	@echo "$(YELLOW)========================================$(NC)"
	@failed=0; \
	for dir in . $(SUBDIRS); do \
		[ "$$dir" = "." ] && continue; \
		echo ""; \
		echo "$(YELLOW)>>> $$dir$(NC)"; \
		$(MAKE) -C $$dir sim || failed=1; \
	done; \
	echo ""; \
	echo "$(YELLOW)========================================$(NC)"; \
	if [ $$failed -eq 0 ]; then \
		echo "$(GREEN)All tests passed!$(NC)"; \
	else \
		echo "$(RED)Some tests failed!$(NC)"; \
		exit 1; \
	fi

.PHONY: lint
lint:
	@echo "$(YELLOW)========================================$(NC)"
	@echo "$(YELLOW)Running Verilator lint$(NC)"
	@echo "$(YELLOW)========================================$(NC)"
	@failed=0; \
	for dir in . $(SUBDIRS); do \
		[ "$$dir" = "." ] && continue; \
		echo ""; \
		echo "$(YELLOW)>>> $$dir$(NC)"; \
		$(MAKE) -C $$dir lint || failed=1; \
	done; \
	echo ""; \
	echo "$(YELLOW)========================================$(NC)"; \
	if [ $$failed -eq 0 ]; then \
		echo "$(GREEN)All lint checks passed!$(NC)"; \
	else \
		echo "$(RED)Some lint checks failed!$(NC)"; \
		exit 1; \
	fi

# Clean all generated files
.PHONY: clean
clean:
	@echo "Cleaning all subdirectories..."
	@for dir in . $(SUBDIRS); do \
		[ "$$dir" = "." ] && continue; \
		$(MAKE) -C $$dir clean; \
	done
	@echo "Done."

# List all modules
.PHONY: list
list:
	@echo "Available modules:"
	@for dir in . $(SUBDIRS); do \
		[ "$$dir" = "." ] && continue; \
		echo "  - $$dir"; \
	done

# Help
.PHONY: help
help:
	@echo "Hack Computer - Build Targets"
	@echo ""
	@echo "  make          - Run all testbenches"
	@echo "  make check    - Run lint and all testbenches"
	@echo "  make sim      - Run all testbenches"
	@echo "  make lint     - Run Verilator lint on all modules"
	@echo "  make clean    - Remove generated files"
	@echo "  make list     - List all modules"
	@echo "  make help     - Show this help"
	@echo ""
	@echo "To run a specific module:"
	@echo "  cd rtl/nand_gate && make"
