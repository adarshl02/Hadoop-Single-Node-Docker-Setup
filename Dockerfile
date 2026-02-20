# Base Ubuntu image
FROM ubuntu:22.04

# Avoid prompts
ENV DEBIAN_FRONTEND=noninteractive

# Update and install required packages
RUN apt update && \
    apt install -y openjdk-8-jdk openssh-server openssh-client wget nano curl && \
    apt clean

# Create required sshd directory
RUN mkdir -p /run/sshd

# Create hadoop user and set password-less sudo
RUN useradd -m -s /bin/bash hdoop && \
    echo "hdoop ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Switch to hadoop user
USER hdoop
WORKDIR /home/hdoop

# Set Java environment
ENV JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
ENV PATH="$PATH:$JAVA_HOME/bin"

# Install Hadoop
ENV HADOOP_VERSION=3.3.6
RUN wget https://downloads.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz && \
    tar -xzf hadoop-${HADOOP_VERSION}.tar.gz && \
    mv hadoop-${HADOOP_VERSION} hadoop && \
    rm hadoop-${HADOOP_VERSION}.tar.gz

# Environment variables for Hadoop
ENV HADOOP_HOME=/home/hdoop/hadoop
ENV HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop
ENV PATH="$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin"

# Add Hadoop + Java env to .bashrc permanently
RUN echo 'export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64' >> ~/.bashrc && \
    echo 'export HADOOP_HOME=/home/hdoop/hadoop' >> ~/.bashrc && \
    echo 'export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$JAVA_HOME/bin' >> ~/.bashrc

# SSH setup for passwordless localhost
RUN mkdir -p /home/hdoop/.ssh && \
    ssh-keygen -t rsa -P "" -f /home/hdoop/.ssh/id_rsa && \
    cat /home/hdoop/.ssh/id_rsa.pub >> /home/hdoop/.ssh/authorized_keys && \
    chmod 700 /home/hdoop/.ssh && \
    chmod 600 /home/hdoop/.ssh/authorized_keys

# Add Hadoop config files
COPY core-site.xml $HADOOP_HOME/etc/hadoop/core-site.xml
COPY hdfs-site.xml $HADOOP_HOME/etc/hadoop/hdfs-site.xml
COPY mapred-site.xml $HADOOP_HOME/etc/hadoop/mapred-site.xml
COPY yarn-site.xml $HADOOP_HOME/etc/hadoop/yarn-site.xml

# Set JAVA_HOME in hadoop-env.sh
RUN echo "export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64" >> $HADOOP_CONF_DIR/hadoop-env.sh

# Create HDFS directories
RUN mkdir -p /home/hdoop/hadoopdata/hdfs/namenode \
    && mkdir -p /home/hdoop/hadoopdata/hdfs/datanode

# Switch back to root
USER root

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose ports
EXPOSE 9870 8088 19888

ENTRYPOINT ["/entrypoint.sh"]
