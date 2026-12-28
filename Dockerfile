<<<<<<< b73c4d48e8a5566c9a876f0fa9f334ce7d20a6af
FROM alpine:3.23@sha256:25109184c71bdad752c8312a8623239686a9a2071e8825f20acb8f2198c3f659 AS base
=======
FROM alpine:3.24 AS base
>>>>>>> e54a47e0dd7a73cd03a4302c5bf2a9b53bd5585b

RUN apk --no-cache add openjdk25

FROM base AS build-vnu

RUN apk add git python3 apache-ant maven

RUN git clone -n https://github.com/validator/validator.git

RUN cd validator \
    && git fetch \
    && git checkout fdabf092e60dfb5a3da810f3003266a19b582452

RUN cd validator \
    && sed -i 's/jetty-version" value="11.0.20"/jetty-version" value="11.0.25"/' build/build.xml \
    && sed -i 's/commons-fileupload-version" value="2.0.0-M2"/commons-fileupload-version" value="2.0.0-M4"/' build/build.xml

RUN cd validator \
    && JAVA_HOME=/usr/lib/jvm/java-25-openjdk python checker.py dldeps

RUN cd validator \
    && JAVA_HOME=/usr/lib/jvm/java-25-openjdk python checker.py --offline build jar

FROM base

RUN apk --no-cache add build-base linux-headers ruby-dev
<<<<<<< b73c4d48e8a5566c9a876f0fa9f334ce7d20a6af
RUN apk --no-cache add curl jq
RUN gem install html-proofer -v 5.2.0
=======
RUN apk --no-cache add curl
RUN gem install html-proofer -v 5.2.1
>>>>>>> e54a47e0dd7a73cd03a4302c5bf2a9b53bd5585b

RUN apk --no-cache add bash

COPY --from=build-vnu /validator/build/dist/vnu.jar /bin/vnu.jar

COPY entrypoint.sh proof-html.rb /

ENTRYPOINT ["/entrypoint.sh"]
