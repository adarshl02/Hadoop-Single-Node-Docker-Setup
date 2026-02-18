#!/bin/bash
set -e

echo "Starting SSH..."
service ssh start

echo "Starting Hadoop services..."

JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
HADOOP_HOME=/home/hdoop/hadoop
HADOOP_DATA_DIR=/home/hdoop/hadoopdata

su - hdoop <<EOF
export JAVA_HOME=${JAVA_HOME}
export HADOOP_HOME=${HADOOP_HOME}
export PATH=\$PATH:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin:${JAVA_HOME}/bin

# Format only first time
if [ ! -d ${HADOOP_DATA_DIR}/hdfs/namenode/current ]; then
  echo "Formatting NameNode..."
  ${HADOOP_HOME}/bin/hdfs namenode -format
fi

${HADOOP_HOME}/sbin/start-dfs.sh
${HADOOP_HOME}/sbin/start-yarn.sh

jps
EOF

echo "Hadoop started successfully!"
tail -f /dev/null
