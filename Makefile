BOARD1_DIR = custom_relay_board
BOARD2_DIR = custom_relay_connector_board

BOARD1_PROJECT = $(BOARD1_DIR)/custom_relay_board.kicad_pro
BOARD1_PCB = $(BOARD1_DIR)/custom_relay_board.kicad_pcb
BOARD1_KIBOT = $(BOARD1_DIR)/config.kibot.yaml

BOARD2_PROJECT = $(BOARD2_DIR)/custom_relay_board_connector.kicad_pro
BOARD2_PCB = $(BOARD2_DIR)/custom_relay_board_connector.kicad_pcb
BOARD2_KIBOT = $(BOARD2_DIR)/config.kibot.yaml

kicad_path ?= kicad

help:
	@echo "Use the following commands:"
	@echo "  make edit-main       - Open custom_relay_board in KiCad"
	@echo "  make edit-connector  - Open custom_relay_connector_board in KiCad"
	@echo "  make kibot-main      - Run KiBot for custom_relay_board"
	@echo "  make kibot-connector - Run KiBot for custom_relay_connector_board"
	@echo "  make kibot           - Run KiBot for both boards"

edit-main:
	$(kicad_path) $(BOARD1_PROJECT) &

edit-connector:
	$(kicad_path) $(BOARD2_PROJECT) &

kibot-main:
	./docker_kibot_linux_allow.sh "kibot -c $(BOARD1_KIBOT) -b $(BOARD1_PCB) -d ./$(BOARD1_DIR)/generated"

kibot-connector:
	./docker_kibot_linux_allow.sh "kibot -c $(BOARD2_KIBOT) -b $(BOARD2_PCB) -d ./$(BOARD2_DIR)/generated"

kibot:
	$(MAKE) kibot-main
	$(MAKE) kibot-connector
