IMAGE_NAME ?= rhel9-dev-toolbox
CONTAINER_ENGINE ?= $(shell command -v podman 2>/dev/null || command -v docker)

.PHONY: build lint create enter podman-create podman-enter clean

build:
	$(CONTAINER_ENGINE) build -t $(IMAGE_NAME) -f Containerfile .

lint:
	bash -n scripts/*.sh bin/* host/*
	@echo "shell syntax OK"

create: build
	toolbox create --image localhost/$(IMAGE_NAME) rhel9-dev

enter:
	toolbox enter rhel9-dev

# Same thing on hosts without the toolbox command, using plain podman.
podman-create: build
	host/toolbox-podman --image localhost/$(IMAGE_NAME) create

podman-enter:
	host/toolbox-podman --image localhost/$(IMAGE_NAME) enter

clean:
	-toolbox rm -f rhel9-dev
	-host/toolbox-podman rm
	-$(CONTAINER_ENGINE) rmi $(IMAGE_NAME)
