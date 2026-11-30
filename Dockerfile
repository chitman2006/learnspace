# Start from the official lightweight Nginx web server image
FROM nginx:alpine

# Build number is passed in by Jenkins (default "local" when built by hand)
ARG BUILD_NUMBER=local

# Copy our website files into the folder Nginx serves
COPY website/ /usr/share/nginx/html/

# Write the build number and deploy time into the page footer
RUN sed -i "s/__BUILD__/${BUILD_NUMBER}/; s/__DATE__/$(date '+%d %b %Y %H:%M')/" /usr/share/nginx/html/index.html

# Docker checks every 30 seconds that the website still responds
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

# The container listens on port 80
EXPOSE 80
