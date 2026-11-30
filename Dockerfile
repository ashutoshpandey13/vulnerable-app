FROM registry.access.redhat.com/ubi9/nodejs-24-minimal:latest

# Switch to root to patch the OS packages
USER 0

# Update OS packages and clean caches
RUN microdnf update -y --nodocs && microdnf clean all && rm -rf /var/cache/yum /var/cache/dnf

WORKDIR /app

# Make the app directory writable for the non-root user
RUN chown 1001:0 /app

# Run the remaining steps as the non-root user
USER 1001

# Copy with ownership for the non-root user
COPY --chown=1001:0 package.json .

# Install production dependencies only
RUN npm install --omit=dev

# Copy with ownership for the non-root user
COPY --chown=1001:0 . .

EXPOSE 3000

CMD ["node", "app.js"]
