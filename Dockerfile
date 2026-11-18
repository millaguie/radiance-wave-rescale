# The official radiance image with libr4d.so rebuilt from the same tag without b264e9b.
ARG RADIANCE_VERSION
FROM stilldeadcode/radiance:${RADIANCE_VERSION}
ARG RADIANCE_VERSION
COPY libr4d.so /opt/radiance/share/radiance/kernels/libr4d.so
LABEL org.opencontainers.image.source="https://github.com/millaguie/radiance-wave-rescale" \
      org.opencontainers.image.description="radiance ${RADIANCE_VERSION} with the h256 prefill softmax rescaled by wave (b264e9b reverted)" \
      org.opencontainers.image.licenses="Apache-2.0"
