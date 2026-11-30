FROM registry.access.redhat.com/ubi9/nodejs-24-minimal:latest

# Switch to root to patch the OS packages
USER 0
# Update OS packages and clean caches
RUN microdnf update -y --nodocs && microdnf clean all && rm -rf /var/cache/yum /var/cache/dnf

WORKDIR /app

# Give the non-root user ownership of the working directory
RUN chown -R 1001:0 /app

# Run as the non-root UBI default user
USER 1001

# Copy with ownership for the non-root user
COPY --chown=1001:0 package.json .

# Install production dependencies only
RUN npm install --omit=dev

# Copy with ownership for the non-root user
COPY --chown=1001:0 . .

EXPOSE 3000

CMD ["node", "app.js"]
