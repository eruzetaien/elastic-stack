# Elasticsearch + Kibana + Filebeat Docker Setup

This README explains how to set up **Elasticsearch**, **Kibana**, **Filebeat**, and a dummy logging container using Docker.

---

## 1. Pull Required Docker Images

```bash
docker pull docker.elastic.co/elasticsearch/elasticsearch:9.3.2
docker pull docker.elastic.co/kibana/kibana:9.3.2
docker pull docker.elastic.co/beats/filebeat:9.3.2
```

## 2. Create Docker Network
Create a dedicated Docker network for Elasticsearch and Kibana to communicate:

```bash
docker network create elastic
```

## 3. Run Elasticsearch

```bash
docker run \
  --name es01 \
  --net elastic \
  -p 9200:9200 \
  -it \
  -m 1GB \
  docker.elastic.co/elasticsearch/elasticsearch:9.3.2
```

> **Note:** Elasticsearch automatically generates an `elastic` user password on first startup. Copy the generated password and enrollment token, which will be used by Kibana and Filebeat to connecting to ElasticSearch.

## 4. Run Kibana

```bash
docker run -d \
  --name kib01 \
  --net elastic \
  -p 5601:5601 \
  docker.elastic.co/kibana/kibana:9.3.2
```

## 5. Run Filebeat

```bash
docker run -d \
  --name=filebeat \
  --user=root \
  --add-host=host.docker.internal:host-gateway \
  --volume="%cd%/filebeat.docker.yml:/usr/share/filebeat/filebeat.yml:ro" \
  --volume="/var/lib/docker/containers:/var/lib/docker/containers:ro" \
  --volume="/var/run/docker.sock:/var/run/docker.sock:ro" \
  --volume="registry:/usr/share/filebeat/data:rw" \
  -e ELASTICSEARCH_HOSTS=https://host.docker.internal:9200 \
  -e ELASTICSEARCH_USERNAME=elastic \
  -e ELASTICSEARCH_PASSWORD=<elastic-password> \
  docker.elastic.co/beats/filebeat:9.3.2 \
  filebeat -e --strict.perms=false
```
> **Notes**:
> - Replace `elastic-password>` with the password retrieved from Elasticsearch logs.
> - The `host.docker.internal` alias allows the container to access services on host machine

## 6. Build and Run Dummy Log Generator App
```bash
docker build -t log-app
docker run -d --name=dummy-log log-app
```

In this setup, the app doesn’t send logs directly to Elasticsearch. Instead, it simply writes all its log output to `stdout`, which Docker captures and stores as container log files. Filebeat is configured to monitor these log files in real time, automatically reading any new entries and forwarding them to Elasticsearch, as specified in [`filebeat.docker.yml`](./filebeat.docker.yml). This way, the app remains unaware of Elasticsearch entirely, while Filebeat handles collecting, enriching, and shipping the logs for storage and visualization in Kibana.

This approach aligns with [Point XI (Logs) of The Twelve-Factor App](https://12factor.net/logs) methodology, which states that applications should treat logs as event streams and not manage log storage or routing themselves. By writing logs to stdout and relying on Filebeat, the app remains simple and stateless with respect to logging. It also enables centralized log management, makes scaling easier, and allows developers or operators to change log destinations without modifying the application code.