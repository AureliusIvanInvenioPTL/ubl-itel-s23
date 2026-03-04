#!/bin/bash

# =========================
# Unisoc Menu V17.5 (Bash)
# =========================

# Direktori utama
currentdir="$(pwd)"
folderums9230="$currentdir/ums9230"
foldersc9863a="$currentdir/sc9863a"
folderums512="$currentdir/ums512"
backupfolder="$currentdir/backup"
input="$currentdir/input"
folderextract="$currentdir/extract"

# Alamat FDL
declare -A addrfdl1=(
  [sc9863a]=0x5000
  [ums512]=0x5500
  [ums9230]=0x65000800
)
declare -A addrfdl2=(
  [sc9863a]=0x9efffe00
  [ums512]=0x9efffe00
  [ums9230]=0x9efffe00
)
declare -A noverify=(
  [ums512]=0x3ee8
  [ums9230]=0x65015f08
  [sc9863a]=0x4ee8
)
declare -A altnoverify=(
  [ums512]=0x3f48
  [ums9230]=0x65015f48
  [sc9863a]=0x4f48
)

partitions="prodnv miscdata blackbox misc trustos sml uboot uboot_log logo fbootlogo l_fixnv1 l_fixnv2 l_runtimenv1 l_runtimenv2 persist l_modem l_deltanv l_gdsp l_ldsp pm_sys teecfg hypervsior boot vendor_boot init_boot dtb dtbo super cache vbmeta metadata vbmeta_systemb vbmeta_vendor vbmeta_system_ext vbmeta_product vbmeta_odm sysdumpdb avbmeta_rs common_rs1 tranfs calinv userdata"

noverifyflash=1
soc=""
device=""
bootmode="reset"
stats="system"

# Fungsi pause
pause() {
  read -p "Tekan enter untuk lanjut..."
}

# Fungsi clear
cls() {
  clear
}

# Fungsi pemilihan SoC/platform
select_soc() {
  while true; do
    cls
    echo "======================================="
    echo "Pilih Soc/platform Model"
    echo "======================================="
    echo "[1] UMS9230"
    echo "[2] SC9863A"
    echo "[3] UMS512"
    echo "[4] Exit"
    read -p "Pilih Model (1-4): " model
    if [[ -z "$model" ]]; then
      echo "Model tidak boleh kosong! Coba lagi"
      pause
      continue
    fi
    case "$model" in
      1) soc="ums9230"; break ;;
      2) soc="sc9863a"; break ;;
      3) soc="ums512"; break ;;
      4) exit 0 ;;
      *) echo "Pilihan tidak valid!"; pause ;;
    esac
  done
}

# Fungsi pemilihan device FDL
select_device() {
  local menu
  case "$soc" in
    ums9230)
      while true; do
        cls
        echo "======= PILIH FDL DL DEVICE ums9230 ======="
        echo "[1] Infinix"
        echo "[2] Itel"
        echo "[3] Realme"
        echo "[4] Tecno"
        echo "=========================================="
        read -p "Pilih (1-4): " menu
        if [[ -z "$menu" ]]; then
          echo "Tidak boleh kosong"
          pause
          continue
        fi
        case "$menu" in
          1) device="infinix"; break ;;
          2) device="itel"; break ;;
          3) device="realme"; break ;;
          4) device="tecno"; break ;;
          *) echo "Pilihan tidak valid!"; pause ;;
        esac
      done
      ;;
    sc9863a)
      while true; do
        cls
        echo "======= PILIH FDL DL DEVICE sc9863a ======="
        echo "[1] Itel"
        echo "[2] Realme"
        echo "==========================================="
        read -p "Pilih (1-2): " menu
        if [[ -z "$menu" ]]; then
          echo "Tidak boleh kosong"
          pause
          continue
        fi
        case "$menu" in
          1) device="itel"; break ;;
          2) device="realme"; break ;;
          *) echo "Pilihan tidak valid!"; pause ;;
        esac
      done
      ;;
    ums512)
      while true; do
        cls
        echo "======= PILIH FDL DL DEVICE ums512 ======="
        echo "[1] Infinix"
        echo "[2] Realme"
        echo "=========================================="
        read -p "Pilih (1-2): " menu
        if [[ -z "$menu" ]]; then
          echo "Tidak boleh kosong"
          pause
          continue
        fi
        case "$menu" in
          1) device="infinix"; break ;;
          2) device="realme"; break ;;
          *) echo "Pilihan tidak valid!"; pause ;;
        esac
      done
      esac

  # Bersihkan fdl lama dan copy fdl baru
  foldervar="folder${soc}"
  folder="${!foldervar}"
  rm -f "$folder/fdl"* 2>/dev/null
  rm -f "$currentdir/custom"* 2>/dev/null
  rm -f "$currentdir/fdl"* 2>/dev/null
  if [[ "$device" != "default" ]]; then
    cp "$folder/$device/fdl"* "$currentdir/" 2>/dev/null
    cp "$folder/custom"* "$currentdir/" 2>/dev/null
  fi
}

# Fungsi generate command
generate_command() {
  if [[ $noverifyflash -eq 1 ]]; then
    noverifyaddr="${noverify[$soc]}"
  else
    noverifyaddr="${altnoverify[$soc]}"
  fi
  addrfdl1val="${addrfdl1[$soc]}"
  addrfdl2val="${addrfdl2[$soc]}"
  foldervar="folder${soc}"
  folder="${!foldervar}"
  chmod +x ./spd_dump
  command="./spd_dump exec_addr $noverifyaddr fdl fdl1-dl.bin $addrfdl1val fdl fdl2-dl.bin $addrfdl2val exec"
}

# Menu utama
main_menu() {
  while true; do
    generate_command
    cls
    cd "$currentdir"
    echo "============================"
    echo "TOOLS UNISOC"
    echo "============================"
    echo "Platform/soc : $soc"
    echo "Hex mode : $noverifyflash. $noverifyaddr"
    echo "Device : $device"
    echo "reboot mode setelah ekseksui : ${stats}"
    echo "============================"
    echo "1. Unlock BootLoader"
    echo "2. Pasang Partisi"
    echo "3. Cadangkan Partisi HP"
    echo "4. Pulihkan cadangan (Tidak stabil di beberapa soc model)"
    echo "5. Ganti Hex mode"
    echo "6. Keluar"
    echo "7. Ubah platform/soc untuk menu"
    echo "8. Menu Tambahan"
    echo "9. Ganti device FDL DL"
    echo "10. Ganti mode reboot "
    echo "============================"
    echo "Note :"
    echo "Batch file ini dibuat oleh @Massatriof16 untuk memudahkan dalam penggunaan spd_dump (spreadtrum flash)"
    echo "serta semua sumber daya spd_dump(spreadtrum flash) pula dibuat oleh @TomKing062 / @QuTick102"
    echo "============================"
    read -p "Masukkan pilihan Anda (1-11): " choice
    if [[ -z "$choice" ]]; then
      echo "Pilihan tidak boleh kosong! Coba lagi"
      pause
      continue
    fi
    case "$choice" in
      1) opsi1_unlock_bootloader ;;
      2) opsi2_pasang_partisi ;;
      3) opsi3_cadangkan_partisi ;;
      4) opsi4_pulihkan_cadangan ;;
      5) opsi5_ganti_hexmode ;;
      6) keluar ;;
      7) return ;;
      8) opsi8_menu_tambahan ;;
      9) select_device ;;
      10) opsi11_boot_mode ;;
      *) echo "Pilihan tidak valid!"; pause ;;
    esac
  done
}

# Opsi 1: Unlock BootLoader
opsi1_unlock_bootloader() {
  cls
  cd "$currentdir"
  echo "======================================="
  echo "Unlock Bootloader"
  echo "======================================="
  echo "PANDUAN PENGGUNAAN :"
  echo "- Matikan Hp anda terlebih dahulu"
  echo "- Tekan dan tahan volume bawah"
  echo "- sambung Hp anda saat melanjutkan dari petnjuk ini"
  echo "- selama proses jangan lepas volume bawah"
  echo "========================================="
  echo "jika sudah siap klik apa saja untuk melanjutkan"
  pause

  command2="./spd_dump exec_addr $noverifyaddr fdl spl-unlock.bin $addrfdl1val"

  echo "======================================="
  echo "MENCADANGKAN Dan MENGHAPUS SPLLOADER"
  echo "perhatian : setelah ini hp tidak akan bisa hidup"
  echo "======================================="

  if [[ ! -f "$currentdir/splloader.bin" ]]; then
    echo "Melakukan backup splloader.bin"
    echo $command path "$currentdir" r splloader r uboot e splloader e splloader_bak reset
    cp "$currentdir/splloader.bin" "$currentdir/backup_spl/" 2>/dev/null
    cp "$currentdir/uboot.bin" "$currentdir/backup_spl/" 2>/dev/null
    sleep 2
    echo "======================================="
  else
    echo "======================================="
    echo "MENGHAPUS SPLLOADER (splloader backup sudah ada)"
    echo "perhatian : setelah ini hp tidak akan bisa hidup"
    echo "======================================="
    $command e splloader e splloader_bak reset
    sleep 5
    echo "======================================="
  fi

  echo "======================================="
  echo "Membuat File Spl Unlock"
  if [[ ! -f "$currentdir/spl-unlock.bin" ]]; then
    gen_spl-unlock splloader.bin
    sleep 5
  else
    echo "File Spl unlock ada, skip..."
  fi
  echo "======================================="
  echo "MEMASANG UBOOT MODIFIKASI"
  $command w uboot fdl2-cboot.bin reset
  pause

  echo "======================================="
  echo "MENGIRIM UNLOCKER BOOTLOADER"
  echo "perhatian : jika terdapat kata perangkat dilepas berarti berhasil"
  $command2
  pause

  echo "======================================="
  echo "MEMBACA STATUS BOOTLOADER"
  echo "recv 64 zero = locked"
  echo "recv 32 string + 16 hash + 16 hash (acak acakan) = unlocked"
  $command path "$folder" verbose 2 read_part miscdata 8192 64 m.bin reset
  sleep 10

  echo "======================================="
  echo "MEMASANG ULANG SPLLOADER dan UBOOT CADANGAN"
  $command w splloader splloader.bin w uboot uboot.bin reset
  pause
}

# Opsi 2: Pasang Partisi
opsi2_pasang_partisi() {
  cls
  cd "$currentdir"
  echo "======================================="
  echo "Pasang Partisi"
  echo "======================================="
  echo "Perhatian Penggunaan :"
  echo "- Letak File yang ingin di flash di folder input"
  echo "- Nama file Harus sesuai dengan Nama partisi Kalian yang ingin diflash"
  echo "- Contoh : Kalian ingin flash boot maka nama file harus boot.img atau boot.bin"
  echo "- Matikan Hp anda terlebih dahulu"
  echo "- Tekan dan tahan volume bawah"
  echo "- sambung Hp anda setelah melanjutkan dri petunjuk ini"
  echo "- Jika Hp bootloop Tekan tombol power dan volume bawah hingga mati dan secepatnya sambungkan"
  echo "========================================="
  echo "jika sudah siap klik apa saja untuk melanjutkan"
  pause
  echo "Memeriksa File yang ada di dalam Folder input..."
  fileList=()
  shopt -s nullglob
  for f in "$input"/*.bin; do
    mv "$f" "${f%.bin}.img"
  done
  for f in "$input"/*.img; do
    fileList+=("$(basename "${f%.img}")")
  done
  if [[ ${#fileList[@]} -eq 0 ]]; then
    echo "Tidak ditemukan file dengan ekstensi .img di direktori input."
    pause
    return
  fi
  echo "File ditemukan:"
  for i in "${!fileList[@]}"; do
    echo "File ke-$((i+1)): ${fileList[$i]}"
  done
  echo "Proses Flash partisi dari Semua File Yang ditemukan..."
  for name in "${fileList[@]}"; do
    command+=" w $name $input/$name.img"
  done
  command+=" $bootmode"
  eval $command
  pause
}

# Opsi 3: Cadangkan Partisi
opsi3_cadangkan_partisi() {
  cls
  cd "$currentdir"
  echo "======================================="
  echo "Cadangkan Partisi"
  echo "======================================="
  echo "Perhatian Penggunaan :"
  echo "- Matikan Hp anda terlebih dahulu"
  echo "- Tekan dan tahan volume bawah"
  echo "- sambung Hp anda setelah lanjut dri petunjuk ini"
  echo "- Jika Hp bootloop Tekan tombol power dan volume bawah hingga mati dan secepatnya sambungkan"
  echo "========================================="
  echo "jika sudah siap klik apa saja untuk melanjutkan"
  pause
  echo "========================================="
  echo "LIST PARTISI :"
  for part in $partitions; do
    echo "$part"
  done
  echo "========================================="
  echo "beberapa partisi yang bisa di backup"
  echo "- nama partisi (contoh: boot, vendor_boot, dll. atau boot_a/boot_b)"
  echo "- all (backup semua partisi kecuali userdata, cache, blackbox)"
  echo "- all_lite (backup semua partisi kecuali userdata, cache, blackbox, inactive slot)"
  echo "- imei (backup partisi imei)"
  echo "========================================"
  read -p "Masukkan nama partisi yang ingin diCadangkan: " partitionbp
  if [[ -z "$partitionbp" ]]; then
    echo "Pilihan tidak boleh kosong! Coba lagi"
    pause
    return
  fi
  commandbackup=""
  for A in $partitionbp; do
      commandbackup+=" r $A"
  done
  echo "Proses Backup partisi $partitionbp..."
  if [[ "$partitionbp" == "imei" ]]; then
   echo " $command path "$backupfolder" r miscdata r prodnv r l_fixnv1 r l_fixnv2 r l_runtimenv1 r l_runtimenv2 $bootmode"
  else
   echo " $command path "$backupfolder" $commandbackup $bootmode"
  fi
  pause
}

# Opsi 4: Pulihkan Cadangan
opsi4_pulihkan_cadangan() {
  cls
  cd "$currentdir"
  echo "======================================="
  echo "Memulihkan Cadangan"
  echo "======================================="
  echo "pastikan kamu sudah melakukan backup sebelumnya"
  echo "segera melakukan restore..."
  $command write_parts "$backupfolder" $bootmode
  pause
}

# Opsi 5: Ganti Hex mode
opsi5_ganti_hexmode() {
  cls
  if [[ $noverifyflash -eq 1 ]]; then
    noverifyflash=2
  else
    noverifyflash=1
  fi
}
opsi11_boot_mode() {
    cls
    echo "=================================="
    echo "   Pilih Mode reboot setelah Ekseksusi "
    echo "==================================="
    echo  "[1] System"
    echo  "[2] reboot recovery"
    echo  "[3] reboot fastbootd"
    echo  "[4] Matikan daya"
    read -p "Pilih (1-4) : " pilihmode
    if [ "$pilihmode" -eq 1 ]; then
      bootmode="reset"
      stats="system"
    elif [ "$pilihmode" -eq 2 ]; then
        bootmode="reboot-recovery"
        stats="recovery"
    elif [ "$pilihmode" -eq 3 ]; then
        bootmode="reboot-fastboot"
        stats="fastboot"
    elif [ "$pilihmode" -eq 4 ]; then
        bootmode="poweroff"
        stats="matikan daya"
    else
        echo "Tetap menggunakan default"
        bootmode="reset"
        stats="system"
    fi

}



# Opsi 8: Menu Tambahan
opsi8_menu_tambahan() {
  while true; do
    cls
    cd "$currentdir"
    echo "========================================="
    echo "MENU TAMBAHAN"
    echo "========================================="
    echo "[1] Hapus Userdata (factory reset)"
    echo "[2] Ganti Slot aktif partisi (a/b)"
    echo "[3] Matikan Device"
    echo "[4] Disable Verity"
    echo "[5] Reset FRP (Teruji untuk device yang Locked)"
    echo "[6] Reboot Recovery"
    echo "[7] Reboot Fastboot"
    echo "========================================="
    read -p "Pilih (1-7): " additional_menu
    if [[ -z "$additional_menu" ]]; then
      echo "Pilihan tidak boleh kosong! Coba lagi"
      pause
      continue
    fi
    case "$additional_menu" in
      1) $command w misc misc-wipe.bin reset; pause ;;
      2) change_slot ;;
      3) $command poweroff; pause ;;
      4) $command verity 0 reset; pause ;;
      5) $command r persist e persist reset; pause ;;
      6) $command reboot-recovery; pause ;;
      7) $command reboot-fastboot; pause ;;
      *) echo "Pilihan tidak valid!"; pause ;;
    esac
    break
  done
}

change_slot() {
  cls
  cd "$currentdir"
  echo "========================================="
  echo "Ganti slot aktif"
  echo "========================================="
  echo "[1] Ganti Slot aktif ke A"
  echo "[2] Ganti Slot aktif ke B"
  echo "========================================="
  read -p "Pilih (1-2): " slot
  echo "Perhatian Penggunaan :"
  echo "- Matikan Hp anda"
  echo "- Tekan volume bawah"
  echo "- sambung Hp anda"
  echo "- Jika Hp bootloop Tekan tombol power dan volume bawah hingga mati dan secepatnya sambungkan"
  echo "========================================="
  echo "jika sudah siap klik apa saja untuk melanjutkan"
  pause
  if [[ -z "$slot" ]]; then
    echo "Pilihan tidak boleh kosong! Coba lagi"
    pause
    return
  fi
  if [[ "$slot" == "1" ]]; then
    $command set_active a reset
  elif [[ "$slot" == "2" ]]; then
    $command set_active b reset
  fi
  pause
}



# Opsi 6: Keluar
keluar() {
  cls
  echo "Terima kasih telah menggunakan alat ini."
  pause
  exit 0
}

# =========================
# MAIN PROGRAM
# =========================
while true; do
  select_soc
  select_device
  main_menu
done
