Recipe for the container environment we use to build LineageOS (or its derivatives).

Expected to be used with IDEs that support the DevContainer convention. For example, in [VSCodium](https://github.com/VSCodium/vscodium) with the [Open Remote - DevContainer](https://open-vsx.org/extension/mythreyak/open-remote-devcontainer) plugin:

1. Run `./init.sh` to initialize necessary persistent dirs and files.
2. Click the "Remote" icon in the lower-left corner of VSCodium. Then choose "Open workspace in container".
3. Use `git config --global user.name <name>` and `git config --global user.email <email>` to tell Git who you are. The setting will persist across container rebuilds.
4. After the container is built and opened, change (Ctrl+K Ctrl+O) to the actual source code directory and start building.

You may need to change the paths of the source tree, the build output directory and the ccache directory in the [DevContainer configuration](./.devcontainer/devcontainer.json). You may also want to change the resource limits and HTTP(S) proxy URLs there.

Additionally, the DevContainer config file expects Podman rootless as container engine. If you use regular Docker, you may need to edit it to make things work.

The configuration uses bind mounts for all persistent stuff, for example the source tree and the build outputs. Bind mounts effectively exposes files or directories on the host to the container. If you use WSL2 (or Docker/Podman Desktop for Windows, which uses WSL2 under the hood), beware that if the host-side directories are on Windows filesystem, in-container operations on them will be unbearably slow. They have to reside in WSL2-native filesystems and be referenced via the `\\wsl$\` UNC paths.
