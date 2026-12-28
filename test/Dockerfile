# Three computers in one container: marta sits at Desk, attic is always on, booth belongs to a client.
FROM debian:trixie-slim
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends \
  systemd systemd-sysv dbus-user-session libpam-systemd openssh-server openssh-client curl ca-certificates git procps
RUN for u in marta attic booth; do useradd -m -s /bin/bash $u && mkdir -p /var/lib/systemd/linger && touch /var/lib/systemd/linger/$u; done
CMD ["/sbin/init"]
