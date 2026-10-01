#!/bin/bash
# ==============================================================================
# TALLER DE SISTEMAS OPERATIVOS - UBUNTU VM + OLLAMA
# Script oficial Ejercicio 9: Automatización de diagnóstico del sistema
# Docente: Mg. Iván Darío Méndez Aguilera
# ==============================================================================

echo "=========================================================="
echo "===             REPORTE DEL SISTEMA UBUNTU             ==="
echo "=========================================================="
echo "Fecha y Hora: $(date)"
echo "Hostname:     $(hostname)"
echo "Kernel:       $(uname -r)"
echo "Arquitectura: $(uname -m)"
echo "Identificador OS: $(uname -o)"

echo ""
echo "--- CPU ---"
echo "Número de vCPUs: $(nproc)"
lscpu | grep -E "Model name|CPU\(s\)|Architecture|Thread\(s\) per core"

echo ""
echo "--- RAM ---"
free -h

echo ""
echo "--- DISCO ---"
df -h /

echo ""
echo "--- ESTADO DE OLLAMA (systemd) ---"
STATUS=$(systemctl is-active ollama 2>/dev/null || echo "inactivo/no instalado")
echo "Estado del servicio: $STATUS"

echo ""
echo "--- PUERTO 11434 (API LOCAL) ---"
if command -v ss &>/dev/null; then
    ss -lntp 2>/dev/null | grep 11434 || echo "Puerto 11434 no está escuchando actualmente"
else
    netstat -tlpn 2>/dev/null | grep 11434 || echo "Puerto 11434 no está escuchando"
fi

echo ""
echo "--- TOP 5 PROCESOS POR CONSUMO DE RAM ---"
ps aux --sort=-%mem | head -n 6

echo ""
echo "=========================================================="
echo "===             FIN DEL REPORTE DEL SISTEMA            ==="
echo "=========================================================="
