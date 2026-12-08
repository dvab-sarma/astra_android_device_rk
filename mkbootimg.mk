#
# Copyright (C) 2021-2022 KonstaKANG
# Copyright (C) 2025 Venkata Atchuta Bheemeswara Sarma Darbha
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/astra/astra_rk
KERNEL_PATH := device/astra/astra_rk-kernel

ASTRA_BOOT_OUT := $(PRODUCT_OUT)/astraboot
$(ASTRA_BOOT_OUT): $(INSTALLED_RAMDISK_TARGET)
	mkdir -p $(ASTRA_BOOT_OUT)
	cp $(KERNEL_PATH)/Image $(ASTRA_BOOT_OUT)
	cp $(PRODUCT_OUT)/ramdisk.img $(ASTRA_BOOT_OUT)


$(INSTALLED_BOOTIMAGE_TARGET): $(ASTRA_BOOT_OUT)
	$(call pretty,"Target boot image: $@")

	# Determine size in bytes, add 10 MiB padding, convert to 512-byte blocks
	BOOT_SIZE_BYTES=`du -s -k $(ASTRA_BOOT_OUT) | awk '{ print $$1 * 1024 }'`; \
	PADDED_BYTES=`expr $$BOOT_SIZE_BYTES + 10485760`; \
	BLOCKS=`expr $$PADDED_BYTES / 512`; \
	echo "Creating boot image with $$BLOCKS blocks..."; \
	dd if=/dev/zero of=$@ bs=512 count=$$BLOCKS; \
	mkfs.fat -F 32 -n "boot" $@; \
	mcopy -s -i $@ $(ASTRA_BOOT_OUT)/* ::


