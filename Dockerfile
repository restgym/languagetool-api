# LanguageTool
# Base image: Ubuntu 22.04, Java 8 (headless JRE), mitmproxy and the RESTgym infrastructure (see infrastructure/api/Dockerfile)
FROM restgym/api-base:java8

# The specifications and the scripts (the distribution of LanguageTool is stored in parts, joined below)
COPY ./apis/languagetool/specifications/ /api/specifications/
COPY ./apis/languagetool/entrypoint.sh ./apis/languagetool/restgym-api-manifest.yaml /api/

# The distribution (190 MB) is stored in parts under 100 MB, the size limit of files on GitHub: join, verify and extract
# them, reading the parts from the build context (copying them into the image would store them in a layer, besides the
# files). The desktop application, the command-line application and the classes of the tests are removed: the server does
# not use them, and they would be counted in the code coverage
RUN --mount=type=bind,source=apis/languagetool,target=/parts \
    cd /tmp \
    && cat /parts/languagetool-api.zip.part-* > languagetool-api.zip \
    && sha256sum -c /parts/languagetool-api.zip.sha256 \
    && python3 -m zipfile -e languagetool-api.zip /api \
    && rm languagetool-api.zip \
        /api/LanguageTool-5.2-SNAPSHOT/languagetool.jar /api/LanguageTool-5.2-SNAPSHOT/languagetool-commandline.jar \
        /api/LanguageTool-5.2-SNAPSHOT/libs/languagetool-core-tests.jar

# The classes of the API, extracted from its distribution to compute the code coverage
RUN python3 /infrastructure/api/extract-classes.py org.languagetool /api/LanguageTool-5.2-SNAPSHOT

# Startup script (in /api): starts the API, the collection of code coverage and the proxy (see infrastructure/api/restgym-api.sh)
ENTRYPOINT ["bash", "/api/entrypoint.sh"]
