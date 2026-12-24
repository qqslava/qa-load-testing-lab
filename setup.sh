#!/usr/bin/env bash
set -e

JMETER_VERSION="5.6.3"
PLUGIN_VERSION="0.7.1"
JMETER_HOME="$HOME/apache-jmeter-${JMETER_VERSION}"

echo "==> Checking JMeter..."
if [ ! -d "$JMETER_HOME" ]; then
  echo "Downloading JMeter ${JMETER_VERSION}..."
  curl -L -o /tmp/jmeter.tgz "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${JMETER_VERSION}.tgz"
  tar -xzf /tmp/jmeter.tgz -C "$HOME"
else
  echo "JMeter already installed at $JMETER_HOME"
fi

echo "==> Installing jmeter-prometheus-plugin ${PLUGIN_VERSION}..."
mkdir -p "$JMETER_HOME/lib/ext"
DOWNLOAD_URL=$(curl -s "https://api.github.com/repos/johrstrom/jmeter-prometheus-plugin/releases/latest" | grep browser_download_url | cut -d '"' -f4)
curl -L -o "$JMETER_HOME/lib/ext/jmeter-prometheus-plugin.jar" "$DOWNLOAD_URL"

echo "==> Configuring user.properties..."
PROPS_FILE="$JMETER_HOME/bin/user.properties"
grep -q "prometheus.ip" "$PROPS_FILE" 2>/dev/null || echo "prometheus.ip=0.0.0.0" >> "$PROPS_FILE"
grep -q "prometheus.port" "$PROPS_FILE" 2>/dev/null || echo "prometheus.port=9270" >> "$PROPS_FILE"

echo "==> Starting monitoring stack (Prometheus + Grafana)..."
docker compose -f "$(dirname "$0")/monitoring/docker-compose.yml" up -d

echo "==> Allowing jmeter port through ufw (if ufw is active)..."
if command -v ufw >/dev/null && sudo ufw status | grep -q "Status: active"; then
  SUBNET=$(docker network inspect qa-lab_default --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}' 2>/dev/null || echo "172.19.0.0/16")
  sudo ufw allow from "$SUBNET" to any port 9270
fi

echo ""
echo "Done. JMeter: $JMETER_HOME/bin/jmeter"
echo "Grafana: http://localhost:3000 (admin/admin)"
echo "Prometheus: http://localhost:9090"
echo ""
echo "Run a test with:"
echo "  $JMETER_HOME/bin/jmeter -n -t jmeter/loadtest.jmx -l /tmp/report.jtl"
