FROM node:24-bookworm-slim

WORKDIR /app

RUN corepack enable

COPY package.json yarn.lock .yarnrc.yml ./

RUN yarn install --immutable

COPY . .

# Set backend URL during Admin build
ARG BACKEND_URL=http://localhost:9000
ENV BACKEND_URL=${BACKEND_URL}

# Build Medusa and its Admin dashboard
RUN yarn build

# Copy Admin dashboard to runtime directory
RUN mkdir -p ./public/admin && \
    cp -a ./.medusa/server/public/admin/. ./public/admin/

# Apply Debian security updates
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

# Remove bundled npm (app uses Yarn)
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

EXPOSE 9000

CMD ["yarn", "start"]
