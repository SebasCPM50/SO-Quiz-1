#!/bin/bash
# ==============================================================================
# Script auxiliar: Pruebas directas de la API REST de Ollama
# Docente: Mg. Iván Darío Méndez Aguilera
# ==============================================================================

ENDPOINT="http://localhost:11434"
MODEL="asistente-ciberseguridad"

echo "=== 1. COMPROBAR ENDPOINT /api/tags (MODELOS DISPONIBLES) ==="
curl -s -X GET "${ENDPOINT}/api/tags" | jq . 2>/dev/null || curl -s -X GET "${ENDPOINT}/api/tags"
echo -e "\n"

echo "=== 2. PROBAR ENDPOINT /api/generate (CONSULTA DIRECTA) ==="
curl -s -X POST "${ENDPOINT}/api/generate" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"${MODEL}\",
    \"prompt\": \"¿Qué es la denegación de servicio distribuida (DDoS)? Responde en 2 párrafos.\",
    \"stream\": false
  }" | jq . 2>/dev/null || curl -s -X POST "${ENDPOINT}/api/generate" -H "Content-Type: application/json" -d "{\"model\":\"${MODEL}\",\"prompt\":\"¿Qué es DDoS?\",\"stream\":false}"
echo -e "\n"

echo "=== 3. PROBAR ENDPOINT /api/chat (CONVERSACIÓN CON ROLES) ==="
curl -s -X POST "${ENDPOINT}/api/chat" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"${MODEL}\",
    \"messages\": [
      {\"role\": \"user\", \"content\": \"¿Cuál es la función del puerto 22 en Linux?\"}
    ],
    \"stream\": false
  }" | jq . 2>/dev/null || curl -s -X POST "${ENDPOINT}/api/chat" -H "Content-Type: application/json" -d "{\"model\":\"${MODEL}\",\"messages\":[{\"role\":\"user\",\"content\":\"¿Función del puerto 22?\"}],\"stream\":false}"
echo -e "\n"

echo "=== 4. PRUEBA DE MANEJO DE ERRORES (MODELO INEXISTENTE) ==="
curl -i -s -X POST "${ENDPOINT}/api/generate" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "modelo-fantasma-no-existe",
    "prompt": "test",
    "stream": false
  }' | head -n 10
echo -e "\n"
