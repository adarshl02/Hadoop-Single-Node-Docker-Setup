# Hadoop Single Node Setup

A Docker-based Hadoop single node cluster for development and testing purposes.

## Overview

This project provides a containerized Hadoop 3.3.6 environment configured to run in pseudo-distributed mode on a single machine. It includes:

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
├── entrypoint.sh          # Starts SSH and Hadoop services
├── mapred-site.xml        # MapReduce configuration
├── yarn-site.xml          # YARN and ResourceManager configuration
└── README.md              # This file
```

## Configuration Details

### Core Configuration (core-site.xml)
- Default filesystem: `hdfs://localhost:9000`
- Temporary directory: `/home/hdoop/hadoopdata/tmp`

### HDFS Configuration (hdfs-site.xml)
- Replication factor: `1` (suitable for single node)
- NameNode directory: `/home/hdoop/hadoopdata/hdfs/namenode`
- DataNode directory: `/home/hdoop/hadoopdata/hdfs/datanode`

### Storage Locations
- HDFS data is stored in `/home/hdoop/hadoopdata/`
- Temporary files in `/home/hdoop/hadoopdata/tmp`

## Getting Started

⏱️ **Note:** Initial setup typically takes **40-50 minutes** depending on your system performance and internet connection. Subsequent builds are cached and much faster.

### 1. Build the Docker Image

```bash
docker build -t hadoop-ubuntu .
```

### 2. Run the Container

 With port exports to access web UIs from your host machine:

```bash
docker run -it -p 9870:9870 -p 8088:8088 --name hadoop-container hadoop-ubuntu
```

**Port Mappings:**
- `9870` - HDFS NameNode Web UI
- `8088` - YARN ResourceManager Web UI

### 3. First Run Initialization

The container entrypoint:

- Starts SSH
- Formats the NameNode on first run if needed
- Starts HDFS and YARN

Verify services are running:

```bash
jps
```

You should see: `NameNode`, `DataNode`, `ResourceManager`, and `NodeManager`.

## Usage

### Web UIs

Once the container is running with port mappings:

- **HDFS NameNode UI**: http://localhost:9870
- **YARN ResourceManager UI**: http://localhost:8088

### HDFS Commands

```bash
# # Enter the running Hadoop container from another terminal tab
docker exec -it hadoop-node bash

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

### Exit Container

```bash
exit
```

### Stop and Remove Container

```bash
docker stop hadoop-container
docker rm hadoop-container
```

## Troubleshooting

### DataNode not starting
- Check logs: `$HADOOP_HOME/logs/`
- Ensure NameNode is formatted: `hdfs namenode -format`
- Verify sufficient disk space

### Permission denied errors
- The `hdoop` user should have a passwordless `sudoers` entry
- SSH key-pair should be in `/home/hdoop/.ssh/`

### Cannot connect to web UIs
- Verify ports are mapped correctly: `docker run -p 9870:9870 -p 8088:8088 ...`
- Check that services are running: `jps` inside container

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
- Replication factor is set to 1; modify `hdfs-site.xml` for multi-node clusters
- Data persists in the container's filesystem; use Docker volumes for persistent storage
- SSH is configured for local passwordless authentication

## Docker Volumes (Optional)

To persist HDFS data between container runs:

```bash
docker run -it \
  -v hadoop_data:/home/hdoop/hadoopdata \
  -p 9870:9870 \
  -p 8088:8088 \
  --name hadoop-container \
  hadoop-ubuntu
```

## Additional Resources

- [Apache Hadoop Documentation](https://hadoop.apache.org/documentation.html)
- [Hadoop 3.3.6 Release Notes](https://hadoop.apache.org/release/3.3.6.html)
- [HDFS Architecture](https://hadoop.apache.org/docs/stable/hadoop-project-dist/hadoop-hdfs/HdfsDesign.html)

## License

This project is provided as-is for educational and development purposes.
