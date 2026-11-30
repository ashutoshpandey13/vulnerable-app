FROM registry.access.redhat.com/ubi9/nodejs-24-minimal:latest

# Switch to root to patch the operating system packages
USER 0
# Update OS packages and clean caches to remove known CVEs
RUN microdnf update -y --nodocs && microdnf clean all && rm -rf /var/cache/yum /var/cache/dnf

WORKDIR /app

# Copy with ownership for the non-root user
COPY --chown=1001:0 package.json .

# Install production dependencies only
RUN npm install --omit=dev

# Copy with ownership for the non-root user
COPY --chown=1001:0 . .

# Make installed modules writable by the non-root group and run as non-root
RUN chown -R 1001:0 /app
USER 1001

EXPOSE 3000

CMD ["node", "app.js"]
