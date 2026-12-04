The method and steps are similar to [DSM 6](https://github.com/sjtuross/syno-iptables/wiki/原始Docker-IPv6-NAT模式-(DSM-6)), and need to be slightly adjusted for DSM 7.

⚠️ Before operation, please make sure that the ip6-related ko and so modules are installed in place

The method of modifying the module loading list `/usr/syno/etc.defaults/iptables_modules_list` does not work in DSM 7. After testing, it is because the system built-in command iptablestool cannot load the module. The reason is unknown.

The most direct way is to modify the `/var/packages/Docker/scripts/start-stop-status` startup script. There is no more elegant way for the time being.

Use the insmod command to load the module before starting docker, and update the `/var/packages/Docker/etc/dockerd.json` file to ensure that the four parameters ipv6, fixed-cidr-v6, ip6tables, and experimental exist, and enable the native IPv6 NAT mode.

```bash # install modules iptablestool --insmod "${DockerServName}" ${InsertModules} $DockerUpdaterBin postinst updatedockerdconf "$(get_install_volume_type)" insmod /lib/modules/nf_nat_ipv6.ko &> /dev/null insmod /lib/modules/nf_nat_masquerade_ipv6.ko &> /dev/null ins mod /lib/modules/ip6t_MASQUERADE.ko &> /dev/null insmod /lib/modules/ip6table_nat.ko &> /dev/null insmod /lib/modules/ip6table_raw.ko &> /dev/null insmod /lib/modules/ip6table_mangle.ko &> /dev/null cat /var/packages/Docker/etc/dockerd.json | jq '. + {experimental: true, "fixed-cidr-v6": "fd07::/64", ip6tables: true, ipv6: true}' > /var/packages/Docker/etc/dockerd.json2; mv -f /var/packages/Docker/etc/dockerd.json{2,}

# start docker
if ! start_docker_daemon; then
exit 1
fi
```
⚠️ Note: **DSM 7.2.1** Docker has been renamed ContainerManager. For docker configuration file modification, refer to the above `/var/packages/ContainerManager/etc/dockerd.json`, and the startup script path is changed to `/var/packages/ContainerManager/scripts/start-stop-status`. In addition, more mods need to be installed, otherwise some mods will not be loaded after restart. The reason is not clear yet. It is suspected that Synology has added restrictions. Unsigned ko will be removed at a certain stage of kernel startup. Modify the script content as follows.

```bash # install modules iptablestool --insmod "${DockerServName}" ${InsertModules} $DockerUpdaterBin postinst updatedockerdconf "$(get_install_volume_type)" # start docker event watcherd /usr/syno/bin/synosystemctl start "${DockerEventWatcherd}" insmod /lib/modules/nfnetlink.ko &> /dev/null ins mod /lib/modules/ip_set.ko &> /dev/null insmod /lib/modules/ip_set_hash_ip.ko &> /dev/null insmod /lib/modules/xt_set.ko &> /dev/null insmod /lib/modules/ip_set_hash_net.ko &> /dev/null insmod /lib/modules/xt_mark.ko &> /dev/null insmod /lib/modules/xt_connmark.ko &> /dev/null insmod /lib/modules/xt_comment.ko &> /dev/null insmod /lib/modules/nf_conntrack_ipv6.ko &> /dev/null insmod /lib/modules/nf_defrag_ipv6.ko &> /dev/null insmod /lib/modules/xt_TPROXY.ko &> /dev/nu ll insmod /lib/modules/xt_socket.ko &> /dev/null insmod /lib/modules/iptable_mangle.ko &> /dev/null insmod /lib/modules/textsearch.ko &> /dev/null insmod /lib/modules/ts_bm.ko &> /dev/null insmod /lib/modules/xt_string.ko &> /dev/null insmod /lib/modules/ip6_tables.ko &> /dev/null insmod /lib/modules/nf_nat.ko &> /dev/null insmod /lib/modules/nf_nat_ipv6.ko &> /dev/null insmod /lib/modules/nf_nat_masquerade_ipv6.ko &> /dev/null insmod /lib/modules/ip6t_MASQUERADE.ko & > /dev/null insmod /lib/modules/ip6table_nat.ko &> /dev/null insmod /lib/modules/ip6table_raw.ko &> /dev/null insmod /lib/modules/ip6table_mangle.ko &> /dev/null cat /var/packages/ContainerManager/etc/dockerd.json | jq '. + {experimental: true, "fixed-cidr-v6": "fd00::/80", ip6tables: true, ipv6: true}' > /var/packages/ContainerManager/etc/dockerd.json2; mv -f /var/packages/ContainerManager/etc/dockerd.json{2,}

# start docker
if ! start_docker_daemon; then
exit 1
fi
```

⚠️ Synology does not create the docker group by default, so you need to create it and fix the permissions

```
sudo synogroup --add docker
sudo chown root:docker /var/run/docker.sock
```

Restart docker (DSM 7.1 needs to restart twice, otherwise the network information will not be displayed in the Docker application, the reason is unknown), and DSM 7.2.1 can also restart the system.

```bash
# DSM 7.1
sudo synopkg restart Docker

# DSM 7.2.1
sudo systemctl restart pkg-ContainerManager-dockerd.service
```

Check docker status

```bash
# DSM 7.1
sudo synopkg status Docker

# DSM 7.2
sudo systemctl status pkg-ContainerManager-dockerd.service
```

Check docker logs

```bash
sudo tail /var/log/Docker/docker.log -n 100
sudo tail /var/packages/Docker/var/log/docker.log -n 100 (DSM 7.1 path changes)
# DSM 7.2.1 path
/var/packages/ContainerManager/var/log/docker.log
```

Test IPv6 connectivity

```bash
sudo docker run --rm busybox ping -6 -c4 2400:3200::1
```
