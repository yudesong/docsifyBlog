FROM nginx:1.27-alpine

# 站点必须部署在根路径：index.html 中使用 /assets-cdn、/assets/images 等根绝对路径
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY docs/ /usr/share/nginx/html/

EXPOSE 80 443