# QA Load Testing Lab

JMeter load test plan for the shop API, with live metrics exported to
Prometheus/Grafana via the jmeter-prometheus-plugin.

## Contents
- `jmeter/loadtest.jmx` - JMeter test plan (register, login, browse, cart, checkout)
- `monitoring/` - docker-compose stack: Prometheus, Grafana, node-exporter, ELK

## Requirements
- Apache JMeter 5.6.3
- jmeter-prometheus-plugin 0.7.1 (https://github.com/johrstrom/jmeter-prometheus-plugin)
  placed in `lib/ext/`, with `prometheus.ip=0.0.0.0` and `prometheus.port=9270`
  set in `bin/user.properties`

## Running
```bash
docker compose -f monitoring/docker-compose.yml up -d
jmeter -n -t jmeter/loadtest.jmx -l /tmp/report.jtl
```

Grafana: http://localhost:3000 (admin/admin), dashboard "JMeter (via prometheus exporter)"

## Quick start

```bash
./setup.sh
```

This installs JMeter, the Prometheus plugin, configures `user.properties`,
starts the monitoring stack, and opens the firewall port for Prometheus scraping.

## Target system under test

This test plan targets the shop API from:
https://github.com/qqslava/qa-portfolio-shop

Before running the load test, start it:
```bash
git clone https://github.com/qqslava/qa-portfolio-shop.git
cd qa-portfolio-shop
docker compose up -d
```

The test plan expects the API at `http://localhost:8000` (see `HTTP Request Defaults` in `loadtest.jmx`).
