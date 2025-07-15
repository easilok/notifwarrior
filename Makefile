CONTAINER=podman

all: release

release: clean
	mkdir -p release
	$(CONTAINER) build -f ./docker/Dockerfile \
		--target binary \
		--output type=local,dest=release .

docker-run:
	cd docker && \
		$(CONTAINER) compose run --rm notifwarrior

docker-build:
	cd docker && \
		$(CONTAINER) compose build notifwarrior

clean:
	rm -rf release/*

.PHONY: clean release docker-run docker-build all
