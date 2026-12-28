This directory gets read-write mounted by the dcodex command, which launches
chatgpt within a docker image based on the CWD. In order to avoid logging in
every time we launch a session, we need to mount a dir, with read-write
permissions, in the container that contains these auth files.

Therefore: Don't save anything here that we don't want codex to have access to.
