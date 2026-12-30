# انتخاب یک ایمیج بیس مناسب
FROM node:20.13.1-alpine

# تعیین دایرکتوری کاری
WORKDIR /ebTaxi

# کپی کردن فایل‌های package.json و package-lock.json
COPY package*.json ./

# نصب وابستگی‌ها
RUN npm install --production && npm install pm2 -g

# کپی بقیه فایل‌های پروژه
COPY . .

# تنظیم پورت
EXPOSE 8081

# دستور اجرا
CMD ["pm2-runtime", "start", "api-server.js"]
