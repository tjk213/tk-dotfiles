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

alias dbuild='docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)"'

# --pull:     Force re-pull of base image
# --no-cache: Don't cache results of RUN lines like `curl claude.ai/install.sh | bash`
alias dbuild-fresh='dbuild --pull --no-cache'

alias dclaude-build='dbuild-fresh -t claude-code "${TKD}/agents/claude"'
alias dcodex-build='dbuild-fresh -t codex "${TKD}/agents/codex"'
alias dgrok-build='dbuild-fresh -t grok "${TKD}/agents/grok"'
alias dmcode-build='dbuild-fresh -t mcode "${TKD}/agents/mcode"'
