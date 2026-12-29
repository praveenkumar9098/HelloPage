# Start from a small nginx image that runs as a normal user (not root), on port 8080
FROM nginxinc/nginx-unprivileged:1.27-alpine

# Install security fixes released after the base image was built
USER root
RUN apk upgrade --no-cache

# Copy our nginx settings and our page into the image
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html

# Switch back to the normal user (ID 101)
USER 101
EXPOSE 8080

# Docker checks this every 15 seconds
HEALTHCHECK --interval=15s --timeout=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz >/dev/null || exit 1
