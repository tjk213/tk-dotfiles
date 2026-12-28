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

##
## Agent container build commands
##

alias dclaude-build='dbuild-fresh -t claude-code "${TKD}/agents/claude"'
alias dcodex-build='dbuild-fresh -t codex "${TKD}/agents/codex"'
alias dgrok-build='dbuild-fresh -t grok "${TKD}/agents/grok"'
alias dmcode-build='dbuild-fresh -t mcode "${TKD}/agents/mcode"'

##
## Agent container run commands
##

dclaude() {
  local USER_SETTINGS=(
    CLAUDE.md
    settings.json
    keybindings.json
    skills
    agents
    commands
    rules
    output-styles
  )

  # Create an unmounted volume named claude-config-XYZ that's tailored to PWD
  # This means that the only history, sessions, contexts or settings of any
  # kind that are shared across directories are those that are explicitly mounted
  # here. And for those we can control which are read-write and which are
  # read-only.
  #
  # NOTE: Multiple sessions within the same directory still share everything.
  local vol="claude-config-$(printf %s "$PWD" | sha256sum | cut -c1-12)"

  local args=(
    -it --rm
    # Mount the current dir 1-to-1 inside the container as the workdir.
    -v "$PWD":"$PWD" --workdir "$PWD"
    -v "${vol}":/home/dev/.claude
  )
  # Mount every user-settings file that exists as read-only inside the container.
  for x in "${USER_SETTINGS[@]}"; do
      if [[ -e "$HOME/.claude/$x" ]]; then
	  args+=(-v "$HOME/.claude/$x:/home/dev/.claude/$x:ro")
      fi
  done

  # Mount credentials.json read-write
  touch "$HOME/.claude/.credentials.json"
  args+=(-v "$HOME/.claude/.credentials.json:/home/dev/.claude/.credentials.json")

  # Launch
  docker run "${args[@]}" claude-code "$@"
}
