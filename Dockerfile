FROM hashicorp/terraform:1.7.7

WORKDIR /workspace

RUN apk add --no-cache \
    zip \
    unzip \
    bash \
    python3 \
    py3-pip \
    curl \
    jq

RUN pip3 install awscli awscli-local --upgrade

COPY . /workspace
RUN chmod +x ./lambda/build_lambdas.sh ./scripts/first_run.sh

ENTRYPOINT ["/bin/bash"]