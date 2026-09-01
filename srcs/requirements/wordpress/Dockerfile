FROM debian:bullseye

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        php7.4 \
        php7.4-fpm \
        php7.4-mysql \
        mariadb-client && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/www/wordpress && \
    cd /tmp && \
    wget https://wordpress.org/wordpress-6.8.1.tar.gz && \
    tar -xzf wordpress-6.8.1.tar.gz -C /var/www && \
    rm wordpress-6.8.1.tar.gz

RUN wget -O /usr/local/bin/wp \
        https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod 755 /usr/local/bin/wp

RUN chmod -R 755 /var/www/wordpress && \
    mkdir -p /run/php

COPY conf/www.conf /etc/php/7.4/fpm/pool.d/www.conf
COPY tools/wpconfig.sh /usr/local/bin/wpconfig.sh

RUN chmod 755 /usr/local/bin/wpconfig.sh

EXPOSE 9000

CMD ["wpconfig.sh"]
