set -x
apk add -q tmux nano htop openssh || apk add tmux nano htop openssh
ssh-keygen -A >/dev/null; mkdir -p /root/.ssh /run/sshd; ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/id_ed25519; cp /root/.ssh/id_ed25519.pub /root/.ssh/authorized_keys; chmod 700 /root /root/.ssh; chmod 600 /root/.ssh/*
sed -i 's/^root:[^:]*/root:*/' /etc/shadow
printf 'PS1="$ "\nexport PS1\ncd\n' > /root/.profile
which tmux nano htop ssh
