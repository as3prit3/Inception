DCOMPOSE = docker compose -f ./src/docker-compose.yml

DATA_PATH = /home/hhadhadi/data

DB_PATH = $(DATA_PATH)/mariadb

WP_PATH = $(DATA_PATH)/wordpress

all: build run

data:
	@sudo mkdir -p $(DB_PATH)
	@sudo mkdir -p $(WP_PATH)
	@echo "✅ Data directories ensured."

build: data
	@$(DCOMPOSE) build
	@echo "🚀 Build completed."

run:
	@$(DCOMPOSE) up -d
	@echo "✅ Containers started."

logs:
	@$(DCOMPOSE) logs -f

stop:
	@$(DCOMPOSE) down
	@echo "🛑 Containers stopped."

clean:
	@$(DCOMPOSE) down -v
	@echo "🗑️ Removed all volumes."

fclean:
	@$(DCOMPOSE) down --rmi all -v
	@sudo rm -rf $(DATA_PATH)
	@echo "🗑️ Removed all images, volumes, and data."

