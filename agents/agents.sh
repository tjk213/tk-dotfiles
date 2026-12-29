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
      if [[ -e "$HOME/.claude/${x}" ]]; then
	  args+=(-v "$HOME/.claude/${x}:/home/dev/.claude/${x}:ro")
      fi
  done

  # Mount credentials.json read-write
  touch "$HOME/.claude/.credentials.json"
  args+=(-v "$HOME/.claude/.credentials.json:/home/dev/.claude/.credentials.json")

  # Launch
  docker run "${args[@]}" claude-code "$@"
}

dcodex()
{
  # host_path:container_path
  local USER_SETTINGS=(
    # Mapping our user config.toml directly to container's user config fails because codex needs write access
    # Solution: remap from user dir to /etc/: this still conveys any settings in the user-level config, let's
    # them be overridden by project-local configs, and also leaves the user config alone for codex to overwrite.
    "$HOME/.codex/config.toml:/etc/codex/config.toml"
    "$HOME/.codex/AGENTS.md:/home/dev/.codex/AGENTS.md"
    "$HOME/.codex/hooks.json:/home/dev/.codex/hooks.json"
    "$HOME/.codex/rules:/home/dev/.codex/rules"
    # Mapping our user skills directly to .codex/skills fails because codex needs write access to .codex/skills/.system.
    # Solution: remap from our user dir to .agents/skills. Codex also imports from this dir, and doesn't need write
    # access in this case.
    "$HOME/.codex/skills:/home/dev/.agents/skills"
  )
  # Create an unmounted volume named codex-config-XYZ that's tailored to PWD
  # This means that the only history, sessions, contexts or settings of any
  # kind that are shared across directories are those that are explicitly mounted
  # here. And for those we can control which are read-write and which are
  # read-only.
  #
  # NOTE: Multiple sessions within the same directory still share everything.
  local vol="codex-config-$(printf %s "$PWD" | sha256sum | cut -c1-12)"
  local args=( -it --rm -v "$PWD":"$PWD" --workdir "$PWD" -v "${vol}":/home/dev/.codex )

  # Mount every user-settings file that exists as read-only inside the container.
  for x in "${USER_SETTINGS[@]}"; do
    if [[ -e "${x%%:*}" ]]; then args+=(-v "${x}:ro"); fi
  done

  # Mount auth dir read-write
  args+=(-v "$TKD/agents/codex/auth":/home/dev/.codex-auth)

  # Launch
  docker run "${args[@]}" codex "$@"
}

export GROK_AUTH_PATH=$TKD/agents/grok/auth/auth.json

dgrok() {
  local USER_SETTINGS=(
    # host config.toml goes in as the lowest-priority layer, so anything saved
    # with /settings in the container's own config.toml still wins
    "$HOME/.grok/config.toml:/etc/grok/managed_config.toml"
    "$HOME/.grok/AGENTS.md:/home/dev/.grok/AGENTS.md"
    "$HOME/.grok/rules:/home/dev/.grok/rules"
    "$HOME/.grok/skills:/home/dev/.grok/skills"
    "$HOME/.grok/commands:/home/dev/.grok/commands"
    "$HOME/.grok/agents:/home/dev/.grok/agents"
    "$HOME/.grok/hooks:/home/dev/.grok/hooks"
  )
  # Create an unmounted volume named grok-config-XYZ that's tailored to PWD
  # This means that the only history, sessions, contexts or settings of any
  # kind that are shared across directories are those that are explicitly mounted
  # here. And for those we can control which are read-write and which are
  # read-only.
  #
  # NOTE: Multiple sessions within the same directory still share everything.
  local vol="grok-config-$(printf %s "$PWD" | sha256sum | cut -c1-12)"
  local args=( -it --rm -v "$PWD":"$PWD" --workdir "$PWD" -v "${vol}":/home/dev/.grok )

  # Mount every user-settings file that exists as read-only inside the container.
  for x in "${USER_SETTINGS[@]}"; do
    if [[ -e "${x%%:*}" ]]; then args+=(-v "${x}:ro"); fi
  done

  # Mount auth dir read-write and point GROK_AUTH_PATH to it
  args+=(-v "$TKD/agents/grok/auth":/home/dev/.grok-auth)
  args+=(-e GROK_AUTH_PATH=/home/dev/.grok-auth/auth.json)

  # Launch
  docker run "${args[@]}" grok "$@"
}

dmcode()
{
  local USER_SETTINGS=(
    # mcode changes config.yaml when it starts and whenever a setting is saved,
    # so it can't be mounted read-only in place; it's copied in at launch instead
    "$HOME/.minimax/config.yaml:/etc/mcode/config.yaml"
    "$HOME/.minimax/AGENTS.md:/home/dev/.minimax/AGENTS.md"
    "$HOME/.minimax/skills:/home/dev/.minimax/skills"
    "$HOME/.minimax/hooks.json:/home/dev/.minimax/hooks.json"
    "$HOME/.minimax/mcp.json:/home/dev/.minimax/mcp.json"
  )
  # Create an unmounted volume named mcode-config-XYZ that's tailored to PWD
  # This means that the only history, sessions, contexts or settings of any
  # kind that are shared across directories are those that are explicitly mounted
  # here. And for those we can control which are read-write and which are
  # read-only.
  #
  # NOTE: Multiple sessions within the same directory still share everything.
  local vol="mcode-config-$(printf %s "$PWD" | sha256sum | cut -c1-12)"
  local args=( -it --rm -v "$PWD":"$PWD" --workdir "$PWD" -v "${vol}":/home/dev/.minimax )

  # Mount every user-settings file that exists as read-only inside the container.
  for x in "${USER_SETTINGS[@]}"; do
    if [[ -e "${x%%:*}" ]]; then args+=(-v "${x}:ro"); fi
  done

  # Mount auth dir read-write
  args+=(-v "$TKD/agents/mcode/auth":/home/dev/.minimax/auth)

  # Copy the host config.yaml over the container's own copy, then start mcode
  args+=(--entrypoint sh)
  local start='[ -f /etc/mcode/config.yaml ] && cp -f /etc/mcode/config.yaml ~/.minimax/config.yaml; exec mcode "$@"'
  docker run "${args[@]}" mcode -c "$start" mcode "$@"
}
