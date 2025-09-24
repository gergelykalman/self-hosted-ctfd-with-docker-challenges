# self-hosted-ctfd-with-docker-challenges

With this guide you'll be able to spin up a CTFd instance that is
capable of spawning docker containers for your challenges for each
user.

Steps to install:
- Install CTFd using the fork: https://github.com/gergelykalman/CTFd
  (use "obts" branch)
- Install the Docker plugin using the fork: https://github.com/gergelykalman/CTFd-Docker-Challenges (use "obts" branch)
- Allow CTFd to talk to the Docker daemon
  - we use TLS auth, so we need to generate certs
    - more info: https://docs.docker.com/engine/daemon/remote-access/
    - create directory for certs:
      - `mkdir /etc/docker/tls`
    - generate certs with `tls/docker_gencert.sh`
      - fill out the variables in the script with the hostname and
        public IP of the server
        - 127.0.0.1 might work for you, but for me with libvirt it didn't
    - test certs with `tls/test.sh`
  - we need to configure dockerd to authenticate the client using TLS
    - more info: https://docs.docker.com/engine/security/protect-access/
    - `systemctl edit docker.service`
    - add this:
      ```
      [Service]
      ExecStart=
      ExecStart=/usr/sbin/dockerd -H fd:// --tlsverify --tlscacert=/etc/docker/tls/ca.pem --tlscert=/etc/docker/tls/server-cert.pem --tlskey=/etc/docker/tls/server-key.pem -H tcp://MY_SERVER_IP_HERE:2376 --containerd=/run/containerd/containerd.sock $DOCKER_OPTS
      ```
    - `systemctl daemon-reload`
    - `systemctl restart docker.service`

