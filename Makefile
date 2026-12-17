RUN = docker run --rm -w /workspace \
	-v zmk-config_workspace:/workspace \
	-v $(CURDIR)/config:/workspace/config \
	-v $(CURDIR):/zmk-config \
	zmkfirmware/zmk-build-arm:stable sh /zmk-config/build.sh

build:
	$(RUN)

reset:
	$(RUN) reset

log:
	$(RUN) log

.PHONY: build reset log
