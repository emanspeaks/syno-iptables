#!/bin/bash
FOLDER=$(cd "$(dirname "$0")";pwd)/..
. $FOLDER/scripts/install_files_only.sh
sudo systemctl restart pkg-ContainerManager-dockerd.service
sudo synofirewall --reload
