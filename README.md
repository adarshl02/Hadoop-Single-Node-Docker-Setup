# Hadoop Multi-Node Setup (Docker Compose)

A Docker-based Hadoop multi-node cluster for development and testing purposes.

## Overview

This project provides a containerized Hadoop 3.3.6 environment configured to run a multi-node cluster with one master and one worker. It includes:

- **Hadoop 3.3.6** - The latest stable version
- **OpenJDK 8** - Java runtime required by Hadoop
- **SSH** - Configured for passwordless localhost connections
- **HDFS** - Hadoop Distributed File System
- **YARN** - Resource management and job scheduling
- **MapReduce** - Distributed data processing framework

## Prerequisites

- Docker
- Docker Compose (optional)
- At least 2GB RAM allocated to Docker
- 5GB free disk space for HDFS and temporary data

## Project Structure

```
.
├── Dockerfile              # Container definition
├── core-site.xml          # Core Hadoop configuration
├── hdfs-site.xml          # HDFS configuration
├── docker-compose.yaml    # Multi-container cluster definition
├── entrypoint.sh          # Starts role-based Hadoop services
├── mapred-site.xml        # MapReduce configuration
├── yarn-site.xml          # YARN and ResourceManager configuration
└── README.md              # This file
```

## Configuration Details

### Core Configuration (core-site.xml)
- Default filesystem: `hdfs://master:9000`
- Temporary directory: `/home/hdoop/hadoopdata/tmp`

### HDFS Configuration (hdfs-site.xml)
- Replication factor: `2` (suitable for 2+ DataNodes)
- NameNode directory: `/home/hdoop/hadoopdata/hdfs/namenode`
- DataNode directory: `/home/hdoop/hadoopdata/hdfs/datanode`

### Storage Locations
- HDFS data is stored in `/home/hdoop/hadoopdata/`
- Temporary files in `/home/hdoop/hadoopdata/tmp`

## Getting Started

⏱️ **Note:** Initial setup typically takes **30 minutes** depending on your system performance and internet connection. Subsequent builds are cached and much faster.

### 1. Build and Start the Cluster

```bash
docker compose up -d --build
```

**Port Mappings:**
- `9870` - HDFS NameNode Web UI
- `8088` - YARN ResourceManager Web UI
- `19888` - MapReduce JobHistory Web UI

### 3. First Run Initialization

The role-based entrypoint does the following:

- Starts SSH
- On `master`: formats NameNode once (if needed), starts NameNode + ResourceManager + JobHistoryServer
- On `worker`: starts DataNode + NodeManager

Verify services are running:
- Master
```bash
# Enter in the master container
docker exec -it master bash

# Switch to hdoop user
su - hdoop

# verify services 
jps
```

Master should show: `NameNode`, `ResourceManager`, `JobHistoryServer`.

- Worker1

```bash
# Enter in the master container
docker exec -it worker1 bash

# Switch to hdoop user
su - hdoop

# verify services 
jps
```

Worker should show: `DataNode`, `NodeManager`.

## Usage

### Web UIs

Once the cluster is running:

- **HDFS NameNode UI**: http://localhost:9870
- **YARN ResourceManager UI**: http://localhost:8088
- **MapReduce JobHistory UI**: http://localhost:19888

### HDFS Commands

```bash
# Enter the master container
docker exec -it master bash

# Switch to the hdoop user
su - hdoop

# Check HDFS status
hdfs dfsadmin -report

# Create a directory
hdfs dfs -mkdir /user

# Upload a file
hdfs dfs -put /path/to/local/file /user/

# List files
hdfs dfs -ls /user/

# View file contents
hdfs dfs -cat /user/filename

# Delete a file
hdfs dfs -rm /user/filename
```

### Run MapReduce Jobs

Example: Word count job

```bash
# Create input data
echo "hello world hadoop spark" | hdfs dfs -put - /user/input.txt

# Run word count
hadoop jar $HADOOP_HOME/share/hadoop/mapreduce/hadoop-mapreduce-examples-3.3.6.jar wordcount /user/input.txt /user/output

# View results
hdfs dfs -cat /user/output/part-r-00000
```

## Stopping Services

### Stop YARN

```bash
stop-yarn.sh
```

### Stop HDFS

```bash
stop-dfs.sh
```

### Stop Cluster

```bash
docker compose down
```

## Troubleshooting

### DataNode not starting
- Check logs: `$HADOOP_HOME/logs/`
- Ensure master container started first and NameNode formatting completed
- Verify sufficient disk space

### Permission denied errors
- The `hdoop` user should have a passwordless `sudoers` entry
- SSH key-pair should be in `/home/hdoop/.ssh/`

### Cannot connect to web UIs
- Verify ports are mapped correctly in `docker-compose.yaml`
- Check that services are running with `jps` in master/worker containers

### Out of memory
- Increase Docker memory allocation
- Adjust `mapred-site.xml` to reduce container memory requests

## Java Configuration

- **Java Home**: `/usr/lib/jvm/java-8-openjdk-amd64`
- **Java Version**: OpenJDK 8
- Environment variable `JAVA_HOME` is set in hadoop-env.sh

## Container User

- **Username**: `hdoop`
- **Home**: `/home/hdoop`
- **Sudo**: Passwordless sudo access enabled

## Notes

- This setup is for **development and testing only**, not for production
- Replication factor is set to 2 for multi-node behavior
- Data persistence is configured via named Docker volumes in `docker-compose.yaml`
- Same Docker image is used for master and worker; role is selected via `NODE_ROLE`

## Docker Volumes

Named volumes are already defined in `docker-compose.yaml` for master and worker HDFS directories.

## Additional Resources

- [Apache Hadoop Documentation](https://hadoop.apache.org/documentation.html)
- [Hadoop 3.3.6 Release Notes](https://hadoop.apache.org/release/3.3.6.html)
- [HDFS Architecture](https://hadoop.apache.org/docs/stable/hadoop-project-dist/hadoop-hdfs/HdfsDesign.html)

## License

This project is provided as-is for educational and development purposes.
