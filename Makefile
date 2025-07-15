CONTAINER=podman

.PHONY: all
all: release

.PHONY: release
release: clean
	mkdir -p release
	$(CONTAINER) build -f ./docker/Dockerfile \
		--target binary \
		--output type=local,dest=release .

.PHONY: clean
clean:
	rm -rf release/*
