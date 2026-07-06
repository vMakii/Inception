NAME = inception
DOCKER_COMPOSE_FILE = ./srcs/docker-compose.yml
DATA_PATH = /home/$(USER)/data

GREEN = \033[0;32m
RED = \033[0;31m
NC = \033[0m

all: build up

build:
	@echo "$(GREEN)Preparation des repertoires pour les volumes...$(NC)"
	@mkdir -p $(DATA_PATH)/mariadb
	@mkdir -p $(DATA_PATH)/wordpress
	@echo "$(GREEN)Construction des images Docker...$(NC)"
	@docker compose -f $(DOCKER_COMPOSE_FILE) build

up:
	@echo "$(GREEN)Lancement de l'infrastructure Inception...$(NC)"
	@docker compose -f $(DOCKER_COMPOSE_FILE) up -d

down:
	@echo "$(RED)Arret des conteneurs...$(NC)"
	@docker compose -f $(DOCKER_COMPOSE_FILE) down

clean: down
	@echo "$(RED)Suppression des images et reseaux...$(NC)"
	@docker system prune -a -f

fclean: clean
	@echo "$(RED)Suppression des volumes et des donnees locales...$(NC)"
	@docker volume ls -q | grep -E '(mariadb|wordpress)' | xargs docker volume rm 2>/dev/null || true
	@sudo rm -rf $(DATA_PATH)

re: fclean all

.PHONY: all build up down clean fclean re