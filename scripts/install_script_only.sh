#!/bin/bash
FOLDER=$(cd "$(dirname "$0")";pwd)/..
sudo cp $FOLDER/start-stop-status /var/packages/ContainerManager/scripts/start-stop-status
sudo systemctl restart pkg-ContainerManager-dockerd.service
sudo synofirewall --reload
