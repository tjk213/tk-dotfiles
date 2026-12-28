####################################################################################
##               ,:                                                         ,:    ##
##             ,' |                                                       ,' |    ##
##            /   :                                                      /   :    ##
##         --'   /       :::::::::::   :::::::::::   :::    :::       --'   /     ##
##         \/ />/           :+:            :+:       :+:   :+:        \/ />/      ##
##         / /_\           +:+            +:+       +:+  +:+          / /_\       ##
##      __/   /           +#+            +#+       +#++:++         __/   /        ##
##      )'-. /           +#+            +#+       +#+  +#+         )'-. /         ##
##      ./  :\          #+#        #+# #+#       #+#   #+#         ./  :\         ##
##       /.' '         ###         #####        ###    ###          /.' '         ##
##     '/'                                                        '/'             ##
##     +                                                          +               ##
##    '                                                          '                ##
####################################################################################
##            Copyright © 2026 Tyler J. Kenney. All rights reserved.              ##
####################################################################################
####################################################################################

FROM debian:stable-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl wget git gh openssh-client less procps jq \
      zip unzip xz-utils file tree ripgrep build-essential pkg-config \
      python3 python3-venv python3-pip nodejs npm \
      sqlite3 dnsutils netcat-openbsd nano \
    && rm -rf /var/lib/apt/lists/*

# Add user matching the ID of the user who builds the container.
ARG UID=1000
ARG GID=1000
RUN groupadd -g $GID dev && useradd -m -u $UID -g $GID -s /bin/bash dev
USER dev

RUN mkdir -p ~/.claude && curl -fsSL https://claude.ai/install.sh | bash
ENV PATH="/home/dev/.local/bin:${PATH}"

# Setting this explicitly moves .claude.json into the config dir, even
# when the given value matches the default.
ENV CLAUDE_CONFIG_DIR=/home/dev/.claude

WORKDIR /workspace
ENTRYPOINT ["claude"]
