# Proyecto Final: AsistenteIA-VM (Ciberseguridad & Análisis de Red)

**Taller de Sistemas Operativos · Laboratorio Máquina Virtual Ubuntu + Ollama**  
**Docente:** Mg. Iván Darío Méndez Aguilera  
**Estudiante:** ssbaslvrr  

---

## 📌 1. Descripción del Proyecto

Este repositorio contiene la solución técnica integral para el laboratorio de despliegue, administración y consumo de un modelo de Inteligencia Artificial local ejecutado en una máquina virtual **Ubuntu 22.04/24.04 LTS** sobre **VirtualBox**.

El sistema integra:
1. **Ollama como servicio del sistema operativo**, gestionado mediante `systemd`.
2. **Modelo personalizado (`asistente-ciberseguridad`)**, creado mediante `Modelfile` con parámetros adaptados a hardware virtual (`num_ctx 4096`, `temperature 0.3`) y especializado en seguridad ofensiva/defensiva y análisis de redes.
3. **API REST local**, consumida mediante endpoints `/api/generate` y `/api/chat`.
4. **Interfaz Web Profesional (`index.html`)**, desarrollada en HTML5/CSS3 y JavaScript nativo, con soporte para:
   - Consulta directa y modo chat conversacional con retención de contexto.
   - Diagnóstico automático de salud del servicio y soporte para resolver restricciones de CORS.
   - Analizador especializado de tráfico de red / Wireshark (clasificando en hechos observables, inferibles, cifrados y verificaciones).
   - Telemetría en tiempo real de latencia (ms) y códigos de estado HTTP.
5. **Scripts de Automatización en Bash**, para diagnóstico del sistema operativo, benchmarks comparativos de modelos y ejecución de pruebas.

---

## 📁 2. Estructura del Repositorio

```text
taller-so-ollama/
├── codigo/
│   ├── index.html            # Interfaz web cliente para consumo de Ollama API
│   ├── Modelfile             # Definición base de 'asistente-ciberseguridad'
│   ├── Modelfile.temp01      # Variante para experimento con temperatura 0.1
│   ├── Modelfile.temp07      # Variante para experimento con temperatura 0.7
│   ├── Modelfile.temp10      # Variante para experimento con temperatura 1.0
│   └── README.md             # Esta documentación técnica
├── scripts/
│   ├── setup_taller.sh       # Script maestro de instalación y configuración
│   ├── reporte_sistema.sh    # Script oficial Ejercicio 9 (diagnóstico del SO)
│   ├── benchmark_modelos.sh  # Script oficial Ejercicio 8 (comparativa de 3 modelos)
│   ├── test_api.sh           # Pruebas cURL directas a la API REST
│   └── ejecutar_ejercicios_1_al_10.sh # Recolector integral de evidencias
├── evidencias/               # Capturas y logs de la ejecución paso a paso
└── informe/                  # Informe final en PDF y formato imprimible
```

---

## 🚀 3. Requisitos y Despliegue Rápido en Ubuntu

### Requisitos del Sistema
- **Máquina Virtual:** Ubuntu 22.04 o 24.04 LTS en VirtualBox.
- **Recursos asignados:** 4 vCPUs, 8 GB de memoria RAM, 40 GB de disco virtual.
- **Red:** Adaptador en modo NAT (comunicación local segura en `127.0.0.1` o `0.0.0.0`).

### Despliegue Automatizado con un solo comando

Desde la terminal de Ubuntu, clone o sitúese en la carpeta del taller y ejecute:

```bash
chmod +x scripts/*.sh
./scripts/setup_taller.sh
```

El script se encargará automáticamente de:
1. Actualizar los repositorios con `apt update`.
2. Instalar herramientas clave: `curl`, `wget`, `git`, `htop`, `net-tools`, `jq`.
3. Instalar el binario oficial de Ollama para Linux.
4. Configurar la unidad de `systemd` para arranque automático y habilitar CORS (`OLLAMA_ORIGINS=*`).
5. Descargar los modelos base (`llama3.2:1b`, `tinyllama`, `qwen2:0.5b`).
6. Compilar el modelo `asistente-ciberseguridad` a partir del `Modelfile`.
7. Ejecutar el diagnóstico `reporte_sistema.sh` y guardar `reporte.txt`.

---

## 🌐 4. Ejecución de la Aplicación Web

Para evitar restricciones de seguridad del navegador al abrir archivos locales (`file://`), inicie un servidor HTTP liviano nativo de Python en Ubuntu:

```bash
cd codigo
python3 -m http.server 8080
```

Abra el navegador web (Firefox o Chromium) en:
👉 **`http://localhost:8080`**

### Verificación de CORS en Ollama
Si el navegador indica que no puede contactar a Ollama en el puerto 11434 por política de mismo origen (CORS), asegúrese de tener configurado el servicio:
```bash
sudo systemctl edit ollama.service
```
Añadir:
```ini
[Service]
Environment="OLLAMA_ORIGINS=*"
```
Y reiniciar:
```bash
sudo systemctl restart ollama
```

---

## 🛠️ 5. Consumo de la API REST vía CLI (cURL)

### 1. Comprobar modelos disponibles:
```bash
curl http://localhost:11434/api/tags
```

### 2. Consulta directa (`/api/generate`):
```bash
curl http://localhost:11434/api/generate -d '{
  "model": "asistente-ciberseguridad",
  "prompt": "¿Qué es una inundación SYN y cómo se mitiga?",
  "stream": false
}'
```

### 3. Modo conversacional con historial (`/api/chat`):
```bash
curl http://localhost:11434/api/chat -d '{
  "model": "asistente-ciberseguridad",
  "messages": [
    {"role": "user", "content": "Analiza el puerto 22 expuesto a Internet."}
  ],
  "stream": false
}'
```

---

## 🛡️ 6. Consideraciones de Seguridad y Buenas Prácticas

1. **Superficie de Red:** Por defecto, Ollama solo debe escuchar en la interfaz loopback (`127.0.0.1:11434`). Exponerlo en `0.0.0.0` en una red pública sin autenticación permite a atacantes remotos descargar modelos maliciosos, extraer pesos de inferencia o provocar denegación de servicio (DoS) por agotamiento de CPU y RAM.
2. **Protección de Datos:** Ninguna clave privada, token JWT, hash de contraseñas ni datos institucionales deben suministrarse en los prompts.
3. **Validación Técnica:** Las respuestas de los LLMs son probabilísticas. Toda inferencia generada debe ser verificada manualmente con herramientas forenses como Wireshark, `netstat`, `auditd` o `tcpdump`.
