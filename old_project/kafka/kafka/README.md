# Loyalty Platform Local - Kafka Helm Chart

This Helm chart deploys Apache Kafka and Zookeeper for local development and testing purposes.

## Prerequisites

- Kubernetes cluster (1.19+)
- Helm 3.0+
- kubectl configured to access your cluster

## Installation

### 1. Add the chart to your local Helm repository

```bash
# Navigate to the chart directory
cd kafka/kafka

# Install the chart
helm install loyalty-kafka . --namespace kafka --create-namespace
```

### 2. Verify the installation

```bash
# Check if pods are running
kubectl get pods -n kafka

# Check services
kubectl get svc -n kafka

# Check the status
helm status loyalty-kafka -n kafka
```

## Configuration

The chart can be configured using the `values.yaml` file or by passing values during installation:

### Key Configuration Options

- **Zookeeper**: Single replica Zookeeper instance
- **Kafka**: Single replica Kafka broker
- **Resources**: Configurable CPU and memory limits
- **Persistence**: Currently using emptyDir (ephemeral storage)

### Example Custom Installation

```bash
helm install loyalty-kafka . \
  --namespace kafka \
  --create-namespace \
  --set kafka.replicaCount=1 \
  --set zookeeper.replicaCount=1 \
  --set kafka.resources.requests.memory=1Gi \
  --set kafka.resources.limits.memory=2Gi
```

## Usage

### Accessing Kafka

Once deployed, Kafka will be available at:
- **Internal**: `loyalty-kafka-kafka:9092`
- **External**: Use port-forwarding for external access

### Port Forwarding for External Access

```bash
# Forward Kafka port to local machine
kubectl port-forward -n kafka svc/loyalty-kafka-kafka 9092:9092

# Forward Zookeeper port to local machine
kubectl port-forward -n kafka svc/loyalty-kafka-zookeeper 2181:2181
```

### Testing Kafka

```bash
# Create a topic
kubectl exec -it -n kafka deployment/loyalty-kafka-kafka -- \
  kafka-topics.sh --bootstrap-server localhost:9092 --create --topic test-topic --partitions 1 --replication-factor 1

# List topics
kubectl exec -it -n kafka deployment/loyalty-kafka-kafka -- \
  kafka-topics.sh --bootstrap-server localhost:9092 --list

# Produce messages
kubectl exec -it -n kafka deployment/loyalty-kafka-kafka -- \
  kafka-console-producer.sh --bootstrap-server localhost:9092 --topic test-topic

# Consume messages
kubectl exec -it -n kafka deployment/loyalty-kafka-kafka -- \
  kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic test-topic --from-beginning
```

## Architecture

```
┌─────────────────┐    ┌─────────────────┐
│   Zookeeper     │    │     Kafka       │
│   Port: 2181    │◄───┤   Port: 9092    │
│   (Coordinator) │    │   (Message      │
│                 │    │    Broker)      │
└─────────────────┘    └─────────────────┘
```

## Troubleshooting

### Check Pod Logs

```bash
# Kafka logs
kubectl logs -n kafka deployment/loyalty-kafka-kafka

# Zookeeper logs
kubectl logs -n kafka deployment/loyalty-kafka-zookeeper
```

### Check Pod Status

```bash
kubectl describe pod -n kafka -l app.kubernetes.io/component=kafka
kubectl describe pod -n kafka -l app.kubernetes.io/component=zookeeper
```

### Common Issues

1. **Pod not starting**: Check resource limits and available resources
2. **Connection refused**: Ensure services are running and ports are correct
3. **Topic creation fails**: Verify Zookeeper connectivity

## Uninstallation

```bash
helm uninstall loyalty-kafka -n kafka
kubectl delete namespace kafka
```

## Development Notes

- This chart is designed for local development and testing
- For production use, consider:
  - Persistent storage
  - Multiple replicas
  - Security configurations
  - Monitoring and logging
  - Resource optimization

## Values Reference

| Parameter | Description | Default |
|-----------|-------------|---------|
| `kafka.replicaCount` | Number of Kafka replicas | `1` |
| `kafka.image.repository` | Kafka image repository | `docker.io/apache/kafka` |
| `kafka.image.tag` | Kafka image tag | `3.7.0` |
| `zookeeper.replicaCount` | Number of Zookeeper replicas | `1` |
| `zookeeper.image.repository` | Zookeeper image repository | `docker.io/library/zookeeper` |
| `zookeeper.image.tag` | Zookeeper image tag | `3.8.4` |
| `service.type` | Service type | `ClusterIP` |
