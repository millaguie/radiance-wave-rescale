
# Appended by CI to upstream's Dockerfile: strip libr4d.so the way upstream's rootfs stage does
# and hand back only that file, so the runner never loads the multi-GB build image.
FROM build AS libr4d-strip
RUN strip --strip-unneeded /stage/opt/radiance/share/radiance/kernels/libr4d.so

FROM scratch AS libr4d-out
COPY --from=libr4d-strip /stage/opt/radiance/share/radiance/kernels/libr4d.so /libr4d.so
