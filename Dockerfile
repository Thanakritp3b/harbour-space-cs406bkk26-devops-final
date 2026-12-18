# build and test 
FROM node:24-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY index.js index.test.js ./
RUN npm test

# runtime img
FROM node:24-slim
WORKDIR /app
ENV NODE_ENV=production
COPY package*.json ./
RUN npm install --omit=dev
COPY --from=build /app/index.js ./
USER node
EXPOSE 4444
CMD ["node", "index.js"]
