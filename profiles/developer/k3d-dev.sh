# shellcheck shell=bash
set -e
# Docker only names a bridge at creation; keep the br- prefix, firewall rules match br-+.
docker network inspect k3d-dev >/dev/null 2>&1 ||
  docker network create -o com.docker.network.bridge.name=br-k3d-dev k3d-dev
exec k3d cluster create --config ~/.config/k3d/dev-cluster.yaml --kubeconfig-update-default "$@"
