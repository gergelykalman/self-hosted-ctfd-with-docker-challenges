#!/bin/bash

set -e

# FILL THESE OUT!
HOSTNAME="FILL_THIS_OUT"
HOSTIP="FILL_THIS_OUT"


BASEDIR=$(dirname "$0")

cd "$BASEDIR"

rm -rf certs
mkdir -p certs

cd certs

echo "[+] Generating CA key and cert"
openssl genrsa -aes256 -passout pass:test -out ca-key.pem 4096
openssl req -subj "/C=US/ST=/L=/O=/OU=/CN=/emailAddress=" -new -x509 -days 3650 -key ca-key.pem -passin pass:test -sha256 -out ca.pem

echo "[+] Generating generate server key, cert and signing"
openssl genrsa -out server-key.pem 4096
openssl req -subj "/CN=$HOSTNAME" -sha256 -new -key server-key.pem -out server.csr
echo subjectAltName = DNS:$HOSTNAME,IP:$HOSTIP,IP:127.0.0.1 >> extfile.cnf
echo extendedKeyUsage = serverAuth >> extfile.cnf
openssl x509 -req -days 3650 -sha256 -in server.csr -CA ca.pem -CAkey ca-key.pem -CAcreateserial -out server-cert.pem -extfile extfile.cnf -passin pass:test

echo "[+] Generating client key, cert and signing"
openssl genrsa -out key.pem 4096
openssl req -subj '/CN=client' -new -key key.pem -out client.csr
echo extendedKeyUsage = clientAuth > extfile-client.cnf
openssl x509 -req -days 365 -sha256 -in client.csr -CA ca.pem -CAkey ca-key.pem -CAcreateserial -out cert.pem -extfile extfile-client.cnf -passin pass:test

echo "[+] Cleaning up and setting perms"
rm -v client.csr server.csr extfile.cnf extfile-client.cnf
chmod -v 0400 ca-key.pem key.pem server-key.pem
chmod -v 0444 ca.pem server-cert.pem cert.pem

echo "[+] Copying files to /etc/docker/tls"
mkdir -p /etc/docker/tls/
for i in ca.pem server-cert.pem server-key.pem
do
	echo -e "\tMoving file $i"
	fname=$(basename "$i")
	cp "$i" "/etc/docker/tls/$fname"
done

