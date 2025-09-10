.PHONY: build up down logs start restart clean

build:
	cd srcs && docker compose build

up:
	cd srcs && docker compose up -d

down:
	cd srcs && docker compose down

logs:
	cd srcs && docker compose logs -f

start: build up

restart: down start

clean:
	cd srcs && docker compose down --volumes --remove-orphans
