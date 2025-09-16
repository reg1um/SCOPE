# Makefile for FastAPI MLOps Docker container management

# Variables
IMAGE_NAME = fastapi-mlops
CONTAINER_NAME = fastapi-container
PORT = 8000
DOCKERFILE_PATH = Dockerfile

# Docker Hub variables (customize these as needed)
DOCKER_HUB_IMAGE = $(IMAGE_NAME):latest
DOCKER_HUB_USER = reg1um

# Default target
.PHONY: help
help:
	@echo "Available commands:"
	@echo "  build           - Build the Docker image"
	@echo "  run             - Build and run the container"
	@echo "  pull            - Pull the Docker image from Docker Hub"
	@echo "  run-pulled      - Run the container using the image pulled from Docker Hub"
	@echo "  start           - Start existing container"
	@echo "  stop            - Stop the container"
	@echo "  restart         - Restart the container"
	@echo "  logs            - Show container logs"
	@echo "  shell           - Open shell in running container"
	@echo "  clean           - Stop and remove container"
	@echo "  rebuild         - Clean, build and run"
	@echo "  status          - Show container status"
	@echo "  test            - Test the API endpoints"

# Build the Docker image
.PHONY: build
build:
	@echo "Building Docker image..."
	docker build -f $(DOCKERFILE_PATH) -t $(IMAGE_NAME) .

# Pull the Docker image from Docker Hub
.PHONY: pull
pull:
	@echo "Pulling Docker image from Docker Hub..."
	docker pull $(DOCKER_HUB_USER)/$(DOCKER_HUB_IMAGE)
	@echo "Tagging pulled image as $(IMAGE_NAME)"
	docker tag $(DOCKER_HUB_USER)/$(DOCKER_HUB_IMAGE) $(IMAGE_NAME)

# Run container using pulled image from Docker Hub
.PHONY: run-pulled
run-pulled: pull
	@echo "Running container from Docker Hub image..."
	@docker rm -f $(CONTAINER_NAME) 2>/dev/null || true
	docker run -d -p $(PORT):80 --name $(CONTAINER_NAME) $(IMAGE_NAME)
	@echo "Container $(CONTAINER_NAME) is running on port $(PORT)"

# Build and run the container
.PHONY: run
run: build
	@echo "Running container..."
	@docker rm -f $(CONTAINER_NAME) 2>/dev/null || true
	docker run -d -p $(PORT):80 --name $(CONTAINER_NAME) $(IMAGE_NAME)
	@echo "Container $(CONTAINER_NAME) is running on port $(PORT)"

# Start existing container
.PHONY: start
start:
	@echo "Starting container..."
	docker start $(CONTAINER_NAME)

# Stop the container
.PHONY: stop
stop:
	@echo "Stopping container..."
	@docker stop $(CONTAINER_NAME) 2>/dev/null || true

# Restart the container
.PHONY: restart
restart: stop start

# Show container logs
.PHONY: logs
logs:
	docker logs $(CONTAINER_NAME)

# Follow container logs
.PHONY: logs-follow
logs-follow:
	docker logs -f $(CONTAINER_NAME)

# Open shell in running container
.PHONY: shell
shell:
	docker exec -it $(CONTAINER_NAME) /bin/bash

# Stop and remove container
.PHONY: clean
clean:
	@echo "Cleaning up..."
	@docker stop $(CONTAINER_NAME) 2>/dev/null || true
	@docker rm $(CONTAINER_NAME) 2>/dev/null || true
	@echo "Container removed"

# Clean, build and run (full rebuild)
.PHONY: rebuild
rebuild: clean build run

# Show container status
.PHONY: status
status:
	@echo "Container status:"
	@docker ps -a --filter name=$(CONTAINER_NAME) --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Test the API endpoints
.PHONY: test
test:
	@echo "Testing GET /predict..."
	@curl -s http://localhost:$(PORT)/predict | jq . || curl -s http://localhost:$(PORT)/predict
	@echo ""
	@echo "Testing POST /predict..."
	@curl -s -X POST http://localhost:$(PORT)/predict \
		-H "Content-Type: application/json" \
		-d '{"size": 1200, "number_of_bedrooms": 3, "has_a_garden": true}' | jq . || \
	curl -s -X POST http://localhost:$(PORT)/predict \
		-H "Content-Type: application/json" \
		-d '{"size": 1200, "number_of_bedrooms": 3, "has_a_garden": true}'

# Remove Docker image
.PHONY: clean-image
clean-image: clean
	@echo "Removing Docker image..."
	@docker rmi $(IMAGE_NAME) 2>/dev/null || true

# Full cleanup (container and image)
.PHONY: clean-all
clean-all: clean-image
	@echo "Full cleanup completed"
