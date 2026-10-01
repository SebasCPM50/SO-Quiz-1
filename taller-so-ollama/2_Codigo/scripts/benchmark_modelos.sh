#!/bin/bash
# ==============================================================================
# Script auxiliar Ejercicio 8: Benchmark comparativo de modelos Ollama
# Mide: Tiempo de respuesta, consumo de RAM y rendimiento en Ubuntu VM
# ==============================================================================

MODELS=("smollm:135m" "qwen2:0.5b" "llama3.2:1b")
PROMPT="Explica brevemente qué es el principio de menor privilegio en ciberseguridad en dos oraciones."

echo "=== INICIANDO BENCHMARK COMPARATIVO DE MODELOS EN UBUNTU ==="
echo "Prompt de evaluación: '$PROMPT'"
echo "------------------------------------------------------------"

printf "%-18s | %-10s | %-12s | %-10s | %-15s\n" "Modelo" "Tamaño" "RAM Proceso" "Latencia" "Estado"
echo "----------------------------------------------------------------------------------"

for MODEL in "${MODELS[@]}"; do
    # 1. Asegurar descarga
    echo "[*] Verificando modelo $MODEL..." >&2
    ollama pull "$MODEL" > /dev/null 2>&1

    # Obtener tamaño desde ollama list
    SIZE=$(ollama list | grep "$MODEL" | awk '{print $3 " " $4}')

    # Medir memoria previa
    MEM_PRE=$(free -m | awk '/Mem:/ {print $3}')

    # 2. Ejecutar inferencia cronometrada
    START=$(date +%s%N)
    RESPONSE=$(curl -s http://localhost:11434/api/generate -d "{
        \"model\": \"$MODEL\",
        \"prompt\": \"$PROMPT\",
        \"stream\": false
    }")
    END=$(date +%s%N)

    # 3. Medir memoria durante/post y latencia
    MEM_POST=$(free -m | awk '/Mem:/ {print $3}')
    MEM_DIFF=$((MEM_POST - MEM_PRE))
    [ $MEM_DIFF -lt 0 ] && MEM_DIFF=0

    DURATION_MS=$(( (END - START) / 1000000 ))

    # Evaluar si respondió con éxito
    SUCCESS=$(echo "$RESPONSE" | grep -o '"done":true')
    STATUS="OK"
    if [ -z "$SUCCESS" ]; then
        STATUS="ERROR"
    fi

    printf "%-18s | %-10s | %-12s | %-10s | %-15s\n" "$MODEL" "$SIZE" "+${MEM_DIFF} MB" "${DURATION_MS} ms" "$STATUS"
done

echo "----------------------------------------------------------------------------------"
echo "Benchmark finalizado. Use estos datos para completar la tabla del Ejercicio 8."
