FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install --omit=dev

COPY . .

EXPOSE 3000

# BACKEND_URL is passed as an environment variable at run time
CMD ["node", "server.js"]
