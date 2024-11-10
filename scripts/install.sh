#!/bin/bash
DEPLOY=/docker/forgejo/runner/runner_shared/build_outputs/ipv6nat/deploy

sudo chown -R root. $DEPLOY
sudo cp $DEPLOY/lib/modules/*.ko /lib/modules/
sudo cp -r $DEPLOY/lib/modules/{ipset,ipvs,raid6,syno,zstd} /lib/modules/
sudo cp -r $DEPLOY/usr/include/* /usr/include/
sudo cp $DEPLOY/usr/sbin/ipset /usr/sbin/
sudo ln -s ipset /usr/sbin/ipset-translate

sudo mkdir -pv /usr/lib/{ip,x}tables
sudo cp -r $DEPLOY/usr/lib/iptables/* /usr/lib/iptables/
sudo cp -r $DEPLOY/usr/lib/xtables/* /usr/lib/xtables/

for filename in $DEPLOY/usr/lib/lib*; do
  if [ -L $filename ]; then
    [ -L /usr/lib/$(basename $filename) ] || sudo cp $filename /usr/lib/
  elif [ ! -f $filename ]; then
    cp $filename /usr/lib/
  fi
done

sudo cp /docker/april/ipv6nat/start-stop-status /var/packages/ContainerManager/scripts/start-stop-status
sudo systemctl restart pkg-ContainerManager-dockerd.service
sudo synofirewall --reload
