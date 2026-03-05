#!/usr/bin/env bash
set -e

echo "ATTENZIONE: questo script può rendere il sistema NON avviabile."
echo "Assicurati di avere backup e una live USB di Pop!_OS 24.04."
read -p "Vuoi continuare? (yes/NO): " go
[ "$go" = "yes" ] || exit 1

sudo true

###############################################################################
# 1) Tentativo di pulizia GNOME (se rimasto qualcosa)
###############################################################################
echo
echo "=== [1] RIMOZIONE PACCHETTI GNOME (se presenti) ==="
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  sudo apt purge -y \
    gnome-shell \
    gnome-session* \
    gdm3 \
    gnome-control-center \
    gnome-terminal \
    ubuntu-desktop \
    ubuntu-gnome-desktop || true

  sudo apt autoremove -y
fi

###############################################################################
# 2) Reinstallazione COSMIC / Pop!_OS desktop
###############################################################################
echo
echo "=== [2] REINSTALLAZIONE COSMIC / POP DESKTOP ==="
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  # Metapacchetti tipici di Pop!_OS 24.04 con COSMIC
  sudo apt install -y \
    pop-desktop \
    pop-desktop-cosmic \
    cosmic-desktop \
    cosmic-session \
    cosmic-greeter \
    cosmic-greeter-daemon || true
fi

###############################################################################
# 3) Driver NVIDIA 580 da zero (GTX 980)
###############################################################################
echo
echo "=== [3] REINSTALLAZIONE DRIVER NVIDIA 580 ==="
echo "Rimuovo tutti i driver NVIDIA e li reinstallo."
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt purge -y 'nvidia-*' system76-driver-nvidia || true
  sudo apt autoremove -y

  sudo apt update

  # Opzione A: driver specifico 580 (probabile nel tuo caso)
  if apt-cache show nvidia-driver-580 >/dev/null 2>&1; then
    sudo apt install -y nvidia-driver-580 system76-driver-nvidia
  else
    # Opzione B: lascia scegliere al sistema
    sudo ubuntu-drivers autoinstall || true
    sudo apt install -y system76-driver-nvidia || true
  fi

  # Rigenera initramfs
  sudo update-initramfs -u -k all || true
fi

###############################################################################
# 4) Reinstall kernel generico e systemd-boot
###############################################################################
echo
echo "=== [4] REINSTALLAZIONE KERNEL E SYSTEMD-BOOT ==="
echo "OPERAZIONE DELICATA: se qualcosa va storto, ti serve la live."
read -p "Procedo davvero? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update

  # Reinstall kernel (adatta se usi un meta diverso, es
