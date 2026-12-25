#!/usr/bin/env bash
#
# Lab 0 setup 
#
#   On VM1:              sudo bash setup.sh vm1
#   On VM2 (the clone):  sudo bash setup.sh vm2
#
# Optional: sudo bash setup.sh <vm1|vm2> [nat_interface] [hostonly_interface]

set -euo pipefail

TEAM="team13"
ROLE="${1:-}"
IFACE_NAT="${2:-enp0s3}"
IFACE_HOSTONLY="${3:-enp0s8}"

NETPLAN_FILE="/etc/netplan/01-lab.yaml"
NETPLAN_BACKUP="/root/netplan-backup"
IDENTITY_MARKER="/var/lib/lab0-identity-done"

step() { echo; echo "==> $*"; }
die()  { echo "ERROR: $*" >&2; exit 1; }

# ---------- 1. Checks before changing anything ----------
if [[ "$ROLE" != "vm1" && "$ROLE" != "vm2" ]]; then
  echo "Usage: sudo bash setup.sh <vm1|vm2> [nat_interface] [hostonly_interface]"
  echo "Check interface names first with: ip -br a"
  exit 1
fi

[[ $EUID -eq 0 ]] || die "run this with sudo."

for iface in "$IFACE_NAT" "$IFACE_HOSTONLY"; do
  ip link show "$iface" >/dev/null 2>&1 \
    || die "interface '$iface' not found. Check names with: ip -br a"
done

if [[ "$ROLE" == "vm1" ]]; then
  HOSTNAME_FQDN="ns1.${TEAM}.bct.lab"
  HOST_IDS=(10 20 30)          # ns1, web, mail
else
  HOSTNAME_FQDN="ns2.${TEAM}.bct.lab"
  HOST_IDS=(11)                # ns2
fi

# ---------- 2. Packages ----------
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
APT=(apt-get -y -o DPkg::Lock::Timeout=300 -o Dpkg::Options::=--force-confold)

step "Updating the system and installing base packages..."
"${APT[@]}" update
"${APT[@]}" dist-upgrade
"${APT[@]}" install openssh-server git curl ca-certificates \
  bind9-dnsutils net-tools ufw tree

# ---------- 3. New identity for the clone (VM2 only, once) ----------
if [[ "$ROLE" == "vm2" && ! -e "$IDENTITY_MARKER" ]]; then
  step "Giving the clone its own machine-id and SSH host keys..."
  rm -f /etc/machine-id
  systemd-machine-id-setup
  rm -f /etc/ssh/ssh_host_*
  dpkg-reconfigure openssh-server
  ssh-keygen -A                # creates any host key that is still missing
  systemctl try-restart ssh
  touch "$IDENTITY_MARKER"
fi

# ---------- 4. Hostname ----------
step "Setting hostname to $HOSTNAME_FQDN..."
hostnamectl set-hostname "$HOSTNAME_FQDN"
HOSTS_LINE="127.0.1.1 $HOSTNAME_FQDN ${HOSTNAME_FQDN%%.*}"
if grep -q '^127\.0\.1\.1' /etc/hosts; then
  sed -i "s/^127\.0\.1\.1.*/$HOSTS_LINE/" /etc/hosts
else
  echo "$HOSTS_LINE" >> /etc/hosts
fi

# ---------- 5. Netplan ----------
step "Writing $NETPLAN_FILE..."
# The installer's own file sorts after 01-lab.yaml, so its settings would win.
# Move it aside (not deleted) and stop cloud-init from writing it again.
for file in /etc/netplan/*.yaml; do
  [[ -e "$file" && "$file" != "$NETPLAN_FILE" ]] || continue
  mkdir -p "$NETPLAN_BACKUP"
  mv "$file" "$NETPLAN_BACKUP/"
  echo "    moved $file to $NETPLAN_BACKUP/"
done
if [[ -d /etc/cloud/cloud.cfg.d ]]; then
  echo "network: {config: disabled}" > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
fi

{
  cat <<EOF
network:
  version: 2
  ethernets:
    ${IFACE_NAT}:            # NAT: Internet and default route
      dhcp4: true
    ${IFACE_HOSTONLY}:            # host-only: the lab network, no gateway
      addresses:
EOF
  for id in "${HOST_IDS[@]}"; do echo "        - 192.168.56.${id}/24"; done
  for id in "${HOST_IDS[@]}"; do echo "        - 2001:db8:56::${id}/64"; done
  cat <<EOF
      nameservers:
        addresses: [192.168.56.10, "2001:db8:56::10"]
        search: [${TEAM}.bct.lab]
EOF
} > "$NETPLAN_FILE"
chmod 600 "$NETPLAN_FILE"
netplan generate               # checks the file; does not apply it

# ---------- 6. Docker (VM1 only) ----------
if [[ "$ROLE" == "vm1" ]]; then
  step "Installing Docker Engine and Compose from Docker's repository..."
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  CODENAME="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"
  ARCH="$(dpkg --print-architecture)"
  echo "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $CODENAME stable" \
    > /etc/apt/sources.list.d/docker.list
  "${APT[@]}" update
  "${APT[@]}" install docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin
  if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
    usermod -aG docker "$SUDO_USER"
  fi
fi

# ---------- 7. Firewall ----------
step "Configuring the firewall (SSH allowed first)..."
ufw allow OpenSSH
ufw --force enable

# ---------- Done ----------
step "Done. The network config is written but NOT applied yet."
echo "    1. sudo netplan try      (press Enter to keep it)"
echo "    2. sudo reboot"
echo "    3. Log in again and check:"
echo "         hostnamectl --static; date"
echo "         ip -br a"
echo "         ping -c2 ubuntu.com"
echo "         sudo ufw status verbose"
if [[ "$ROLE" == "vm1" ]]; then
  echo "         docker run --rm hello-world"
  echo "         docker compose version"
else
  echo "         ping -c2 192.168.56.10"
fi
