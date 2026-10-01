#!/bin/bash
# ==============================================================================
# SCRIPT DE RECOLECCIÓN DE EVIDENCIAS: EJERCICIOS 1 AL 10
# Taller de Sistemas Operativos - Ubuntu VM + Ollama
# Docente: Mg. Iván Darío Méndez Aguilera
# ==============================================================================

OUT_DIR="$(dirname "$(pwd)")/evidencias"
mkdir -p "$OUT_DIR"

log_file="$OUT_DIR/salida_ejercicios_completos.log"
exec > >(tee -i "$log_file")
exec 2>&1

echo "======================================================================"
echo "          EJECUCIÓN DE EJERCICIOS PRÁCTICOS DEL TALLER               "
echo "======================================================================"
echo "Fecha de inicio: $(date)"
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 1 · Identificación del sistema operativo"
echo "----------------------------------------------------------------------"
echo ">>> lsb_release -a"
lsb_release -a
echo ""
echo ">>> uname -a"
uname -a
echo ""
echo ">>> lscpu"
lscpu | head -n 25
echo ""
echo ">>> free -h"
free -h
echo ""
echo ">>> lsblk"
lsblk
echo ""
echo ">>> df -h"
df -h /
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 2 · Gestión de paquetes"
echo "----------------------------------------------------------------------"
echo ">>> apt policy htop curl git"
apt policy htop curl git
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 3 · Procesos antes y después de la IA"
echo "----------------------------------------------------------------------"
echo ">>> Consumo previo a inferencia (free -h):"
free -h
echo ">>> Top 5 procesos por CPU:"
ps aux --sort=-%cpu | head -n 6
echo ">>> Top 5 procesos por RAM:"
ps aux --sort=-%mem | head -n 6
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 4 · Administración del servicio Ollama con systemd"
echo "----------------------------------------------------------------------"
echo ">>> 1. Estado inicial de Ollama:"
systemctl status ollama --no-pager | head -n 12
echo ""
echo ">>> 2. Deteniendo servicio Ollama (sudo systemctl stop ollama)..."
sudo systemctl stop ollama
echo ">>> 3. Verificando que endpoint no responde:"
curl -s --connect-timeout 2 http://127.0.0.1:11434/api/tags || echo "[ESPERADO]: No se pudo conectar a 127.0.0.1:11434 (Servicio detenido)"
echo ""
echo ">>> 4. Reiniciando servicio Ollama (sudo systemctl start ollama)..."
sudo systemctl start ollama
sleep 2
echo ">>> 5. Verificando que endpoint vuelve a responder:"
curl -s http://127.0.0.1:11434/api/tags
echo ""
echo ">>> 6. Registros del servicio (journalctl -u ollama -n 15 --no-pager):"
journalctl -u ollama -n 15 --no-pager
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 5 · Procesos, señales y servicios"
echo "----------------------------------------------------------------------"
echo ">>> 1. PID del proceso de Ollama:"
pgrep -a ollama
PID=$(pgrep -f "ollama serve" | head -n 1)
if [ -n "$PID" ]; then
    echo ">>> 2. Inspección detallada del proceso con PID $PID:"
    ps -fp "$PID"
fi
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 6 · Red y puerto de Ollama"
echo "----------------------------------------------------------------------"
echo ">>> 1. Socket a la escucha en el puerto 11434:"
ss -lntp | grep 11434 || netstat -tlpn | grep 11434
echo ""
echo ">>> 2. Endpoint local vía cURL:"
curl -s http://127.0.0.1:11434/api/tags
echo ""
echo ">>> 3. Interfaces y direcciones IP de la máquina virtual:"
ip -br addr
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 7 · Almacenamiento de modelos"
echo "----------------------------------------------------------------------"
echo ">>> Espacio disponible en disco (df -h /):"
df -h /
echo ">>> Modelos descargados y sus tamaños (ollama list):"
ollama list
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 8 · Rendimiento y selección del modelo"
echo "----------------------------------------------------------------------"
ollama ps
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 9 · Automatización con Bash"
echo "----------------------------------------------------------------------"
echo ">>> Ejecución de reporte_sistema.sh:"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/reporte_sistema.sh" ]; then
    bash "$SCRIPT_DIR/reporte_sistema.sh"
fi
echo ""

echo "----------------------------------------------------------------------"
echo "EJERCICIO 10 · IA como herramienta de apoyo del sistema operativo"
echo "----------------------------------------------------------------------"
echo ">>> Consulta de diagnóstico del sistema enviada al modelo local:"
DIAG_INPUT="free: $(free -h | grep Mem) | disk: $(df -h / | tail -n 1) | ollama: $(systemctl is-active ollama)"
echo "Datos de entrada: $DIAG_INPUT"
echo ""
echo ">>> Respuesta generada por asistente-ciberseguridad:"
curl -s -X POST http://localhost:11434/api/generate -d "{
    \"model\": \"asistente-ciberseguridad\",
    \"prompt\": \"Interpreta estas métricas de la máquina virtual: $DIAG_INPUT. Indica si el consumo es normal y si hay alertas.\",
    \"stream\": false
}" | jq -r '.response' 2>/dev/null || true
echo ""

echo "======================================================================"
echo "          EJECUCIÓN FINALIZADA - EVIDENCIAS REGISTRADAS               "
echo "======================================================================"
