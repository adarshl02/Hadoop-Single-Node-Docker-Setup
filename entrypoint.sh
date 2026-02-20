#!/bin/bash
set -e

echo "Starting SSH..."
service ssh start

echo "Starting Hadoop services for role: ${NODE_ROLE:-worker}"

JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
HADOOP_HOME=/home/hdoop/hadoop
HADOOP_DATA_DIR=/home/hdoop/hadoopdata
NODE_ROLE=${NODE_ROLE:-worker}

su - hdoop <<EOF
export JAVA_HOME=${JAVA_HOME}
export HADOOP_HOME=${HADOOP_HOME}
export PATH=\$PATH:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin:${JAVA_HOME}/bin

if [ "${NODE_ROLE}" = "master" ]; then
  if [ ! -d ${HADOOP_DATA_DIR}/hdfs/namenode/current ]; then
    echo "Formatting NameNode..."
    ${HADOOP_HOME}/bin/hdfs namenode -format -force
  fi

  ${HADOOP_HOME}/bin/hdfs --daemon start namenode
  ${HADOOP_HOME}/bin/yarn --daemon start resourcemanager
  ${HADOOP_HOME}/bin/mapred --daemon start historyserver
  echo "Master services started (NameNode, ResourceManager, JobHistoryServer)."
else
  ${HADOOP_HOME}/bin/hdfs --daemon start datanode
  ${HADOOP_HOME}/bin/yarn --daemon start nodemanager
  echo "Worker services started (DataNode, NodeManager)."
fi

jps
EOF

echo "Hadoop started successfully!"
tail -f /dev/null
