PREFIX ?= /usr/local
BINDIR = $(PREFIX)/bin
SERVICE_DIR = /etc/systemd/system

SERVICE_NAME = hardware-power-sync.service
SCRIPT_NAME = bridge-power-modes.sh

.PHONY: install uninstall enable disable restart status

install:
	@echo "Installing $(SCRIPT_NAME) to $(BINDIR)..."
	install -Dm755 $(SCRIPT_NAME) $(DESTDIR)$(BINDIR)/$(SCRIPT_NAME)
	@echo "Installing $(SERVICE_NAME) to $(SERVICE_DIR)..."
	install -Dm644 $(SERVICE_NAME) $(DESTDIR)$(SERVICE_DIR)/$(SERVICE_NAME)
	@echo "Reloading systemd daemon..."
	systemctl daemon-reload
	@echo "Installation complete. Use 'make enable' to enable and start the service."

uninstall:
	@echo "Stopping and disabling $(SERVICE_NAME)..."
	-systemctl disable --now $(SERVICE_NAME) 2>/dev/null || true
	@echo "Removing files..."
	rm -f $(DESTDIR)$(SERVICE_DIR)/$(SERVICE_NAME)
	rm -f $(DESTDIR)$(BINDIR)/$(SCRIPT_NAME)
	@echo "Reloading systemd daemon..."
	systemctl daemon-reload
	@echo "Uninstall complete."

enable:
	@echo "Enabling and starting $(SERVICE_NAME)..."
	systemctl enable --now $(SERVICE_NAME)

disable:
	@echo "Disabling and stopping $(SERVICE_NAME)..."
	systemctl disable --now $(SERVICE_NAME)

restart:
	@echo "Restarting $(SERVICE_NAME)..."
	systemctl restart $(SERVICE_NAME)

status:
	@systemctl status $(SERVICE_NAME)
