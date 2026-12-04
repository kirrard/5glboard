FROM tomcat:9.0-jdk17-temurin

RUN apt-get update \
    && apt-get install -y --no-install-recommends rsyslog \
    && rm -rf /var/lib/apt/lists/*

RUN rm -rf /usr/local/tomcat/webapps/ROOT
COPY target/board.war /usr/local/tomcat/webapps/ROOT.war
RUN printf '%s\n' \
    'module(load="imuxsock")' \
    '*.* /var/log/syslog' \
    > /etc/rsyslog.conf

EXPOSE 8080

CMD ["sh", "-c", "rsyslogd -N1 && rsyslogd -iNONE && exec catalina.sh run"]
