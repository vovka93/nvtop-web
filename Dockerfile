FROM nvidia/cuda:13.0.1-base-ubuntu24.04

RUN apt-get update && \
  apt-get install -y --no-install-recommends \
  wget \
  nvtop \
  && wget -qO- https://github.com/yudai/gotty/releases/download/v1.0.1/gotty_linux_amd64.tar.gz | tar xz -C /usr/local/bin \
  && apt-get remove -y wget \
  && apt-get autoremove -y \
  && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

EXPOSE 8080

CMD ["gotty", "-w", "nvtop"]
