#!/bin/bash

if [[ ! -v HOST ]]
then
    echo "[-] Don't forget to set \$HOST before invoking!"
    exit 1
fi

docker --tlsverify --tlscacert=certs/ca.pem --tlscert=certs/cert.pem --tlskey=certs/key.pem -H=$HOST:2376 version

