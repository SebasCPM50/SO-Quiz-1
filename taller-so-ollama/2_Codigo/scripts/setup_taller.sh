#!/bin/bash
# ==============================================================================
# SCRIPT MAESTRO DE AUTOMATIZACIÓN DEL TALLER OLLAMA EN UBUNTU
# Taller de Sistemas Operativos - Docente: Mg. Iván Darío Méndez Aguilera
# ==============================================================================

set -e

echo "=========================================================="
echo "  PASO 1: ACTUALIZACIÓN DE ÍNDICES Y PAQUETES BASE"
echo "=========================================================="
sudo apt update
sudo apt install -y curl wget git pciutils lshw htop net-tools jq

echo "=========================================================="
echo "  PASO 2: INSTALACIÓN DE OLLAMA"
echo "=========================================================="
if ! command -v ollama &>/dev/null; then
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "[OK] Ollama ya está instalado."
fi

ollama -v
which ollama

echo "=========================================================="
echo "  PASO 3: CONFIGURACIÓN DE SYSTEMD Y SOPORTE CORS"
echo "=========================================================="
# Crear drop-in de systemd para permitir peticiones web locales (CORS)
sudo mkdir -p /etc/systemd/system/ollama.service.d/
cat <<EOF | sudo tee /etc/systemd/system/ollama.service.d/override.conf
[Service]
Environment="OLLAMA_ORIGINS=*"
Environment="OLLAMA_HOST=0.0.0.0:11434"
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now ollama
sudo systemctl restart ollama
sleep 3
systemctl status ollama --no-pager

echo "=========================================================="
echo "  PASO 4: DESCARGA DE MODELOS BASE"
echo "=========================================================="
echo "[*] Descargando modelo liviano y eficiente: llama3.2:1b..."
ollama pull llama3.2:1b

echo "[*] Descargando modelos de comparación para benchmark..."
ollama pull tinyllama || true
ollama pull qwen2:0.5b || true

echo "=========================================================="
echo "  PASO 5: CONSTRUCCIÓN DEL MODELO ASISTENTE-CIBERSEGURIDAD"
echo "=========================================================="
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
MODELFILE_PATH="${PARENT_DIR}/codigo/Modelfile"

if [ -f "$MODELFILE_PATH" ]; then
    ollama create asistente-ciberseguridad -f "$MODELFILE_PATH"
else
    echo "Construyendo Modelfile en línea..."
    cat <<EOF > /tmp/Modelfile.tmp
FROM llama3.2:1b
PARAMETER temperature 0.3
PARAMETER num_ctx 4096
SYSTEM """
Eres un asistente académico especializado en ciberseguridad y sistemas operativos.
Responde de forma técnica, clara, rigurosa y estructurada en idioma español.
Cuando expliques un concepto:
1. Define el concepto.
2. Explica cómo funciona.
3. Presenta un ejemplo académico.
4. Incluye consideraciones de seguridad.
"""
EOF
    ollama create asistente-ciberseguridad -f /tmp/Modelfile.tmp
fi

echo "[*] Listando modelos instalados:"
ollama list

echo "=========================================================="
echo "  PASO 6: GENERACIÓN DE REPORTE DEL SISTEMA (EJERCICIO 9)"
echo "=========================================================="
chmod +x "${SCRIPT_DIR}/reporte_sistema.sh"
"${SCRIPT_DIR}/reporte_sistema.sh" | tee "${PARENT_DIR}/reporte.txt"

echo "=========================================================="
echo "  DESPLIEGUE FINALIZADO EXITOSAMENTE"
echo "  Para abrir la interfaz web en Ubuntu:"
echo "  cd ${PARENT_DIR}/codigo && python3 -m http.server 8080"
echo "  Luego abre en Firefox: http://localhost:8080"
echo "=========================================================="
