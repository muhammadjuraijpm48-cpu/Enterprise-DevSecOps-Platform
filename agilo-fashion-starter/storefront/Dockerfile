
FROM node:24-bookworm-slim

WORKDIR /app

# Enable Corepack for Yarn
RUN corepack enable

# Activate the frontend's Yarn version
RUN corepack prepare yarn@1.22.19 --activate

# Copy dependency files
COPY package.json yarn.lock ./

# Install dependencies
RUN yarn install --frozen-lockfile

# Copy storefront source code
COPY . .

# Build Next.js application
RUN yarn build

# Storefront port
EXPOSE 8000

# Start production storefront
CMD ["yarn", "start"]

