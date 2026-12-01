
#!/usr/bin/env bash
set -Eeuo pipefail

# ==================================================
# Docker + Docker Compose V2 + Metasploitable 2
# Ubuntu 26.04
# ==================================================

CONTAINER_NAME="metasploitable2"
IMAGE="tleemcjr/metasploitable2:latest"
INSTALL_DIR="/opt/metasploitable2"

if [[ $EUID -ne 0 ]]; then
    echo "Executa este script com sudo."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "ubuntu" || "$VERSION_ID" != "26.04" ]]; then
    echo "Este script destina-se ao Ubuntu 26.04."
    exit 1
fi

echo "[1/6] Actualizar sistema..."
apt-get update

echo "[2/6] Activar repositório Universe..."
apt-get install -y software-properties-common
add-apt-repository -y universe
apt-get update

echo "[3/6] Instalar Docker e Docker Compose V2..."
apt-get install -y docker.io docker-compose-v2

echo "[4/6] Activar Docker..."
systemctl enable --now docker

docker --version
docker compose version

echo "[5/6] Descarregar imagem Metasploitable 2..."
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

docker pull "$IMAGE"

echo "[6/6] Criar configuração Docker Compose..."

cat > docker-compose.yml <<'EOF'
services:
  metasploitable2:
    image: tleemcjr/metasploitable2:latest
    container_name: metasploitable2
    stdin_open: true
    tty: true
    restart: unless-stopped
    command: /bin/sh -c "/bin/services.sh && exec /bin/bash"
    ports:
      - "21:21/tcp"
      - "23:23/tcp"
      - "25:25/tcp"
      - "111:111/tcp"
      - "111:111/udp"
      - "139:139/tcp"
      - "445:445/tcp"
      - "512:512/tcp"
      - "513:513/tcp"
      - "514:514/tcp"
      - "1099:1099/tcp"
      - "1524:1524/tcp"
      - "2049:2049/tcp"
      - "2049:2049/udp"
      - "2121:2121/tcp"
      - "3306:3306/tcp"
      - "3632:3632/tcp"
      - "5432:5432/tcp"
      - "5900:5900/tcp"
      - "6000:6000/tcp"
      - "6667:6667/tcp"
      - "6697:6697/tcp"
      - "8009:8009/tcp"
      - "8180:8180/tcp"
EOF

echo "A iniciar Metasploitable 2..."

docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

docker compose up -d

echo ""
echo "=========================================="
echo " INSTALAÇÃO CONCLUÍDA"
echo "=========================================="

docker ps --filter "name=$CONTAINER_NAME"

echo ""
echo "Portas publicadas:"
docker port "$CONTAINER_NAME"

echo ""
echo "COMANDOS ÚTEIS:"
echo "Entrar no container:"
echo "docker exec -it $CONTAINER_NAME bash"
echo ""
echo "Ver serviços:"
echo "docker exec $CONTAINER_NAME netstat -tulpn"
echo ""
echo "Ver logs:"
echo "docker logs $CONTAINER_NAME"
echo ""
echo "Parar:"
echo "cd $INSTALL_DIR && docker compose down"
echo ""
echo "Directoria: $INSTALL_DIR"
