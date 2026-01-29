#!/bin/bash

if [ $# -ne 1 ]; then
    echo "ERROR: STM32 Firmware required"
    exit 1
fi

start=$(date +%s)

# Erase STM32 Flash
/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin/STM32_Programmer_CLI \
  -c port=SWD \
  -e all

# Flash ESP8285 Firmware
/Users/aivs/Library/Arduino15/packages/esp8266/tools/python3/3.7.2-post1/python3 -I /Users/aivs/Library/Arduino15/packages/esp8266/hardware/esp8266/3.1.2/tools/upload.py --chip esp8266 --port /dev/cu.usbserial-A5069RR4 --baud 115200 --before default_reset --after hard_reset write_flash 0x0 ESP-01F-OTA.ino.bin

# Flash ESP8285 LittleFS
/Users/aivs/Library/Arduino15/packages/esp8266/tools/python3/3.7.2-post1/python3 \
/Users/aivs/Library/Arduino15/packages/esp8266/hardware/esp8266/3.1.2/tools/upload.py \
  --chip esp8266 \
  --port /dev/cu.usbserial-A5069RR4 \
  --baud 115200 \
  --before default_reset \
  --after hard_reset \
  write_flash 0xBB000 \
  ESP-01F-OTA.mklittlefs.bin

# Flash STM32 Bootloader
/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin/STM32_Programmer_CLI \
  -c port=SWD \
  -w STM32F103RCT6-Bootloader.bin 0x08000000 \
  -v \
  -rst

# Flash STM32 Firmware Octavia A7 UDS
/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin/STM32_Programmer_CLI \
  -c port=SWD \
  -w $1 0x08010000 \
  -v \
  -rst

end=$(date +%s)
echo "Прошивка завершилась за $((end - start)) секунд"