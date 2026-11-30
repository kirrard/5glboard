# Build from the package root. JDBC driver is bundled under app/WEB-INF/lib.
FROM tomcat:9.0-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/ROOT
COPY app/ /usr/local/tomcat/webapps/ROOT/.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
