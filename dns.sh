#!/bin/bash
set -x
zones=$(dirname $0)/named-zonefiles
src=$zones/bind
[ -d $zones ] || git clone ssh://github.com/majestrate/named-zonefiles.git $zones

cd $zones ; git pull ; cd -

dst=/var/lib/bind

# if any zone file is not yet in $dst it is a new zone, so named needs a
# full restart to pick up its named.conf.local entry; otherwise a reload is enough
action=reload
for zone in "$src"/*.zone ; do
    if [ ! -e "$dst/$(basename "$zone")" ] ; then
        action=restart
    fi
done

cp -av "$src"/*.zone "$dst"/ || exit
systemctl $action named
