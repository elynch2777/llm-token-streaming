FROM ubuntu:20.04

# set the timezone
# Set environment variables to avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Los_Angeles
# Set timezone and install packages
RUN apt-get update \
    && apt-get install -y tzdata \
    && ln -fs /usr/share/zoneinfo/$TZ /etc/localtime \
    && dpkg-reconfigure --frontend noninteractive tzdata \
    && apt-get install -y \
        build-essential \
        python3 \
        python3-pip \
        python3-setuptools \
        apt-utils \
        libxext6 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY /modules/guardian /usr/local/bin/guardian
COPY build-ubuntu.sh /usr/local/bin/build.sh
COPY server.sh /usr/local/bin/server.sh

# pip install -r /guardian/requirements.txt
RUN chmod +x /usr/local/bin/build.sh \
    && chmod +x /usr/local/bin/server.sh \
    && /usr/local/bin/build.sh

# start up server on boot
CMD ["/usr/local/bin/server.sh"]
