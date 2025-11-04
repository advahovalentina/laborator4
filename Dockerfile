FROM debian:12
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates \
    apache2 \
    php libapache2-mod-php php-mysql \
    mariadb-server \
    supervisor \
    tar \
 && rm -rf /var/lib/apt/lists/*

# Нужные модули Apache/PHP
RUN a2dismod mpm_event || true \
 && a2enmod mpm_prefork \
 && a2enmod php8.2 \
 && a2enmod rewrite

# Задаём ServerName отдельным conf-файлом
RUN printf "ServerName localhost\n" > /etc/apache2/conf-available/servername.conf \
 && a2enconf servername

# Подготовим каталоги и права
RUN mkdir -p /var/log/mysql /run/mysqld /var/www/html \
 && chown -R mysql:mysql /run/mysqld /var/log/mysql \
 && chown -R www-data:www-data /var/www/html

# Ставим WordPress
WORKDIR /tmp
RUN curl -L https://wordpress.org/latest.tar.gz -o wp.tar.gz \
 && tar -xzf wp.tar.gz && rm -f wp.tar.gz \
 && rm -rf /var/www/html/* \
 && mv wordpress /var/www/html/wordpress \
 && chown -R www-data:www-data /var/www/html/wordpress

# Твои конфиги (ВНИМАНИЕ: apache2.conf больше НЕ копируем!)
COPY files/apache2/000-default.conf      /etc/apache2/sites-available/000-default.conf
COPY files/php/php.ini                   /etc/php/8.2/apache2/php.ini
COPY files/mariadb/50-server.cnf         /etc/mysql/mariadb.conf.d/50-server.cnf
COPY files/supervisor/supervisord.conf   /etc/supervisor/supervisord.conf
# Если есть готовый wp-config.php — раскомментируй следующую строку:
# COPY files/wp/wp-config.php /var/www/html/wordpress/wp-config.php

VOLUME ["/var/lib/mysql", "/var/log"]
EXPOSE 80
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
