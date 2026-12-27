#!/usr/bin/env bash
# Starts LanguageTool in RESTgym: see /infrastructure/api/restgym-api.sh

source /infrastructure/api/restgym-api.sh

restgym_run_api 8081 \
    java -javaagent:/infrastructure/jacoco/org.jacoco.agent-0.8.12-runtime.jar=includes=*,output=tcpserver,port=12345,address=127.0.0.1 \
        -Dfile.encoding=UTF-8 \
        -cp /api/LanguageTool-5.2-SNAPSHOT/languagetool-server.jar org.languagetool.server.HTTPServer --port 8081
