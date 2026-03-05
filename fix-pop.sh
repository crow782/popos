#!/usr/bin/env bash
set -e

echo "ATTENZIONE: questo script può rendere il sistema NON avviabile."
echo "Usalo solo se sai come ripristinare da live USB."
read -p "Vuoi continuare? (yes/NO): " go
[ "$go" = "yes" ] || exit 1

sudo true

###############################################################################
# 1) Pulizia GNOME (pacchetti principali)
###############################################################################
echo
echo "=== [1] RIMOZIONE PACCHETTI GNOME PRINCIPALI ==="
echo "Questo proverà a rimuovere gnome-shell, gnome-session, gdm3 e meta GNOME."
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  sudo apt purge -y \
    gnome-shell \
    gnome-session* \
    gdm3 \
    ubuntu-desktop \
    ubuntu-gnome-desktop \
    gnome-control-center \
    gnome-terminal || true

  sudo apt autoremove -y
fi

###############################################################################
# 2) Reinstallazione COSMIC (metapacchetti Pop!_OS 24.04)
###############################################################################
echo
echo "=== [2] REINSTALLAZIONE COSMIC DESKTOP ==="
echo "Reinstallo i metapacchetti COSMIC / Pop!_OS."
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  # Metapacchetti tipici (adatta se il nome differisce sulla tua installazione)
  sudo apt install -y \
    pop-desktop \
    pop-desktop-cosmic \
    cosmic-desktop \
    cosmic-session \
    cosmic-greeter || true
fi

###############################################################################
# 3) Driver NVIDIA GTX 980 da zero
###############################################################################
echo
echo "=== [3] REINSTALLAZIONE DRIVER NVIDIA ==="
echo "Rimuovo driver NVIDIA e li reinstallo (usa il ramo consigliato da Pop!_OS)."
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt purge -y 'nvidia-*' system76-driver-nvidia || true
  sudo apt autoremove -y

  sudo apt update
  # Scegli il driver raccomandato (es. 535 o quello che Pop propone)
  sudo apt install -y nvidia-driver-535 system76-driver-nvidia || true

  # Rigenera initramfs
  sudo update-initramfs -u -k all || true
fi

###############################################################################
# 4) Reinstall kernel generico e systemd-boot
###############################################################################
echo
echo "=== [4] REINSTALLAZIONE KERNEL E BOOTLOADER (systemd-boot) ==="
echo "Questo è POTENZIALMENTE DISTRUTTIVO. Assicurati di avere una live USB pronta."
read -p "Procedo davvero? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  # Reinstall kernel generico (adatta se Pop usa un meta diverso)
  sudo apt install -y --reinstall \
    linux-image-generic \
    linux-headers-generic || true

  # Reinstall systemd-boot (Pop!_OS usa systemd-boot, NON GRUB)
  sudo apt install -y systemd-boot-efi || true

  # Reinstalla il bootloader nella EFI
  sudo bootctl install || true

  # Rigenera initramfs ancora per sicurezza
  sudo update-initramfs -u -k all || true
fi

###############################################################################
# 5) Installazione KDE Plasma come sessione aggiuntiva
###############################################################################
echo
echo "=== [5] INSTALLAZIONE KDE PLASMA ==="
echo "Installa KDE Plasma (sessione selezionabile dal greeter)."
read -p "Procedo? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt update
  sudo apt install -y kde-standard sddm || true

  echo
  echo "Se ti viene chiesto il display manager predefinito, puoi scegliere:"
  echo "- cosmic-greeter (o gdm-like) se vuoi mantenere quello di Pop"
  echo "- sddm se preferisci il login stile KDE"
  echo "Puoi cambiare in seguito con: sudo dpkg-reconfigure <display-manager>"
fi

###############################################################################
# 6) Pulizia finale
###############################################################################
echo
echo "=== [6] PULIZIA FINALE ==="
read -p "Eseguo apt autoremove e apt clean? (yes/NO): " ans
if [ "$ans" = "yes" ]; then
  sudo apt autoremove -y
  sudo apt clean
fi

echo
echo "Operazioni completate. Riavvia il sistema e prova le sessioni COSMIC e KDE dal login."
