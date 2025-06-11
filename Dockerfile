FROM php:8.2-alpine AS base

ENV APPUSR=twigger
ENV APPGRP=twigger

RUN addgroup -S $APPGRP && adduser -S $APPUSR -G $APPGRP
RUN mkdir -p /home/$APPUSR && chown -R $APPUSR:$APPGRP /home/$APPUSR
RUN mkdir -p /home/$APPUSR/bin && chown -R $APPUSR:$APPGRP /home/$APPUSR/bin
ENV PATH="/home/$APPUSR/bin:$PATH"

USER $APPUSR
ENV COMPOSER_HOME=/home/$APPUSR/composer
RUN (cd /tmp; \
    curl https://getcomposer.org/installer -o composer-setup.php  \
    && php composer-setup.php --install-dir=/home/$APPUSR/bin \
    && mv /home/$APPUSR/bin/composer.phar /home/$APPUSR/bin/composer)

FROM base AS build
RUN mkdir -p /home/$APPUSR/cli && chown -R $APPUSR:$APPGRP /home/$APPUSR/cli
WORKDIR /home/$APPUSR/cli
COPY --chown=twigger:twigger composer.json .
RUN composer install --optimize-autoloader
COPY --chown=twigger:twigger . .
RUN chmod +x /home/$APPUSR/cli/twigger.php
RUN ln -s /home/$APPUSR/cli/twigger.php /home/$APPUSR/bin/twigger
RUN ln -s /home/$APPUSR/cli/vendor/bin/* /home/$APPUSR/bin/

FROM build AS app
WORKDIR /home/$APPUSR/app
CMD ["twigger", "lint:twig"]