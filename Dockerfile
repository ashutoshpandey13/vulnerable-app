FROM registry.access.redhat.com/ubi9/nodejs-24-minimal:latest AS build

# Patch the OS packages to their latest fixed versions
USER 0
RUN microdnf update -y --nodocs && microdnf clean all && rm -rf /var/cache/yum /var/cache/dnf

# Create the app directory owned by the non-root user so npm can write to it
WORKDIR /app
RUN chown 1001:0 /app

# Run the dependency install as the non-root user
USER 1001

COPY --chown=1001:0 package.json .

# Install production dependencies only (no package-lock.json in the build context, so npm install is used)
RUN npm install --omit=dev

# Final stage: minimal runtime image
FROM registry.access.redhat.com/ubi9/nodejs-24-minimal:latest

# Patch the OS packages and remove npm, which the CMD does not use at run time
USER 0
RUN microdnf update -y --nodocs && microdnf remove -y npm && microdnf clean all && rm -rf /var/cache/yum /var/cache/dnf

# Create the app directory owned by the non-root user
WORKDIR /app
RUN chown 1001:0 /app

# Copy only the installed production dependencies from the build stage
COPY --from=build --chown=1001:0 /app/node_modules ./node_modules

# Copy the application sources, readable by the non-root user
COPY --chown=1001:0 . .

# Run the application as the non-root user
USER 1001

EXPOSE 3000

CMD ["node", "app.js"]
