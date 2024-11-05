#!/bin/bash
FOLDER=$(cd "$(dirname "$0")";pwd)/..
sudo cp -r $FOLDER/ko/* /lib/modules/
sudo cp -r $FOLDER/so/* /usr/lib/iptables/
#cp $FOLDER/iptables_modules_list /usr/syno/etc.defaults/iptables_modules_list
sudo cp $FOLDER/start-stop-status /var/packages/ContainerManager/scripts/start-stop-status
#sudo synogroup --add docker
#sudo chown root:docker /var/run/docker.sock
sudo systemctl restart pkg-ContainerManager-dockerd.service
sudo synofirewall --reload
