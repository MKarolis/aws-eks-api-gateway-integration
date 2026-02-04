FROM node:20-alpine

COPY package*.json ./
COPY app.js ./
RUN npm ci

CMD ["npm", "start"]
