#!/bin/bash

dir=$(dirname $0)
. ${dir}/common.sh

# Adapted for Linux 6.12. The hwmon rework of the driver (commits
# 486842db3b79..6d44e43f225f, v5.4+) changed the register-to-channel
# mapping: temp1-4 are now TR1-4, temp5 is LTD, temp6-9 are DTS1-4,
# tcpu_mask/vsen_mask are derived from VT_ADC_CTRL0/1/2 and VT_ADC_MD,
# and *_min/*_max/*_alarm/*_type attributes are exported. The register
# dump and the attribute list below were adjusted accordingly; the
# DTS block is enabled via PFE bit7 and all SMI_STS alarm bits are 0.

modprobe -r i2c-stub 2>/dev/null
modprobe i2c-stub chip_addr=0x2c bank_reg=0xff bank_mask=0x07 bank_start=0x00 bank_end=0xfe
if [ $? -ne 0 ]
then
	echo must be root
	exit 1
fi

adapter=$(grep -H "SMBus stub driver" /sys/class/i2c-dev/*/name | cut -f1 -d: | cut -f5 -d/ | cut -f2 -d-)

regs00=(31 43 ff ff ff ff ff ff 00 01 00 ff 5c 50 c5 51
	ff ff ff ff ff ff ff ff 00 00 ff ff ff ff ff ff
	fe d5 03 00 fb 00 0f 0f 0f ff 02 0a 00 02 ff 00
	00 00 00 a0 00 00 68 2a ef 50 00 44 00 db 09 73
	29 07 23 22 00 00 2c 00 00 00 00 00 44 03 00 00
	73 01 00 00 32 03 00 00 38 03 00 00 46 00 46 00
	46 01 00 00 00 00 00 00 00 00 ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff 50 c5 51 ff ff ff
	ff 1f ff 1f ff 1f ff 1f ff 1f ff 1f ff 1f ff 1f
	ff 1f ff 1f 00 00 00 00 ff ff ff ff ff ff ff ff
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 ff ff ff ff 00 00 00 00 00 00 00 00
	10 00 00 00 00 00 03 00 00 00 40 ff ff 1f 01 ff
	0f 0f 0f 0f 4f ff 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 ff ff 60 7f 00 00 00 0f 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 ff 00)

regs01=(ff 07 00 00 ff 07 00 00 ff 07 00 00 ff 07 00 00
	ff 07 00 00 ff 07 00 00 ff 07 00 00 ff 07 00 00
	ff 07 00 00 ff 07 00 00 ff 07 00 00 ff 07 00 00
	ff 07 00 00 ff 07 00 00 ff 07 00 00 ff 07 00 00
	ff 07 00 00 64 5f 55 50 ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff 1f ff 1f ff 1e ff 1e ff 1e ff 1e ff 1e ff 1e
	ff 1e ff 1e ff 1e ff 1e ff 1e 50 c5 51 ff ff ff
	ff 07 00 00 ff 07 00 00 ff 07 00 00 ff ff ff ff
	64 5f 55 50 64 5f 55 50 64 5f 55 50 64 5f 55 50
	64 5f 55 50 64 5f 55 50 64 5f 55 50 64 5f 55 50
	78 73 64 5f 78 73 64 5f 78 73 64 5f 78 73 64 5f
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	4f 00 00 00 00 ff ff ff 00 00 00 00 00 00 00 ff
	00 00 00 00 ff ff ff ff 01 ff ff ff ff ff ff ff
	ff ff ff ff 40 01 00 ff 00 00 00 00 00 ff 02 01)

regs02=(98 01 00 40 01 00 01 01 00 00 00 00 03 ff 12 62
	00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 ff ff ff ff ff ff ff
	f8 80 f8 80 f8 80 f8 80 f8 80 f8 80 f8 80 f8 80
	00 a0 00 00 00 00 00 00 00 00 00 ff 00 00 00 00
	90 01 08 00 00 00 00 00 ff ff ff ff ff ff ff ff
	20 00 00 00 08 00 00 00 00 ff 00 ff 00 00 00 00
	00 00 00 00 ff ff ff ff ff ff 50 c5 51 ff ff ff
	03 10 ff ff 00 00 00 00 00 00 00 00 00 00 00 00
	00 00 00 00 00 00 00 00 00 00 00 00 f3 f3 f3 f3
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff 07 ff ff 00 00 00 00 00 00 00 00 00 00 00 ff
	00 00 00 07 00 00 00 07 00 00 00 07 00 00 00 07
	00 00 00 07 00 00 00 07 00 00 00 07 00 00 00 07
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff 02)

regs03=(01 02 00 00 7f 0a 0a 00 02 04 05 00 00 00 00 00
	8e 2c 7f 7f 08 08 84 84 00 ff ff 10 00 ff ff ff
	47 3c 5a 5a 53 53 53 53 00 00 00 00 14 14 14 14
	19 1e 28 32 2f 6f af ff 26 2b 30 35 00 20 40 60
	19 23 2d 37 8c aa c8 e6 19 23 2d 37 8c aa c8 e6
	00 80 00 ff ff ff ff ff 8e 2c 8c 8c 00 00 00 00
	ff ff ff ff 00 00 00 00 00 00 00 00 ff ff ff ff
	00 00 00 00 ff ff ff ff ff ff 50 c5 51 ff ff ff
	00 00 00 00 00 00 00 00 ff ff ff ff ff ff ff ff
	00 00 80 00 00 07 ff ff ff ff ff ff ff ff ff ff
	00 ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff 03)

regs04=(00 00 00 00 00 00 ff ff 00 00 00 00 00 00 ff ff
	5a 5a 5a 5a 5a 5a ff ff ff ff ff ff ff ff ff ff
	53 53 53 53 53 53 ff ff ff ff ff ff ff ff ff ff
	19 23 2d 37 8c aa c8 e6 19 23 2d 37 8c aa c8 e6
	19 23 2d 37 8c aa c8 e6 19 23 2d 37 8c aa c8 e6
	19 23 2d 37 8c aa c8 e6 19 23 2d 37 8c aa c8 e6
	ff ff ff ff 8c 8c 8c 8c 8c 8c ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff 50 c5 51 ff ff ff
	ff ff ff ff ff ff ff ff 3c 50 3c 50 3c 50 3c 50
	3c 50 3c 50 3c 50 3c 50 33 33 33 33 33 33 33 33
	00 00 00 00 00 00 ff ff 00 00 00 00 00 00 00 00
	8e 2c 7f 7f 00 00 00 00 00 00 00 00 ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff 04)

regs05=(ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff 50 c5 51 ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff
	ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff 05)

i2cset -f -y ${adapter} 0x2c 0xff 0x0 b
i=0
while [ $i -lt ${#regs00[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs00[$i]} b
	i=$(($i + 1))
done

i2cset -f -y ${adapter} 0x2c 0xff 0x1 b
i=0
while [ $i -lt ${#regs01[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs01[$i]} b
	i=$(($i + 1))
done

i2cset -f -y ${adapter} 0x2c 0xff 0x2 b
i=0
while [ $i -lt ${#regs02[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs02[$i]} b
	i=$(($i + 1))
done

i2cset -f -y ${adapter} 0x2c 0xff 0x3 b
i=0
while [ $i -lt ${#regs03[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs03[$i]} b
	i=$(($i + 1))
done

i2cset -f -y ${adapter} 0x2c 0xff 0x4 b
i=0
while [ $i -lt ${#regs04[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs04[$i]} b
	i=$(($i + 1))
done

i2cset -f -y ${adapter} 0x2c 0xff 0x5 b
i=0
while [ $i -lt ${#regs05[*]} ]
do
	i2cset -f -y ${adapter} 0x2c $i 0x${regs05[$i]} b
	i=$(($i + 1))
done

i2cset -y -f ${adapter} 0x2c 0xff 0	# re-select bank 0

echo nct7904 0x2c > /sys/class/i2c-dev/i2c-${adapter}/device/new_device

base=$(getbase ${adapter} 002c)
if [ "${base}" = "" -o ! -d "${base}" ]
then
	echo fail: No hwmon device
	exit 1
fi

cd ${base}

attrs=(
	fan1_alarm fan1_input fan1_min fan2_alarm fan2_input fan2_min \
	fan4_alarm fan4_input fan4_min fan5_alarm fan5_input fan5_min \
	fan6_alarm fan6_input fan6_min fan7_alarm fan7_input fan7_min \
	fan8_alarm fan8_input fan8_min in3_alarm in3_input in3_max \
	in3_min in5_alarm in5_input in5_max in5_min in7_alarm \
	in7_input in7_max in7_min in9_alarm in9_input in9_max \
	in9_min in11_alarm in11_input in11_max in11_min in13_alarm \
	in13_input in13_max in13_min in15_alarm in15_input in15_max \
	in15_min in16_alarm in16_input in16_max in16_min in20_alarm \
	in20_input in20_max in20_min name pwm1 pwm1_enable \
	pwm2 pwm2_enable pwm3 pwm3_enable pwm4 pwm4_enable \
	temp1_alarm temp1_crit temp1_crit_hyst temp1_input temp1_max temp1_max_hyst \
	temp1_type temp2_alarm temp2_crit temp2_crit_hyst temp2_input temp2_max \
	temp2_max_hyst temp2_type temp3_alarm temp3_crit temp3_crit_hyst temp3_input \
	temp3_max temp3_max_hyst temp3_type temp4_alarm temp4_crit temp4_crit_hyst \
	temp4_input temp4_max temp4_max_hyst temp4_type temp5_alarm temp5_crit \
	temp5_crit_hyst temp5_input temp5_max temp5_max_hyst temp5_type temp6_alarm \
	temp6_crit temp6_crit_hyst temp6_input temp6_max temp6_max_hyst temp6_type \
	temp7_alarm temp7_crit temp7_crit_hyst temp7_input temp7_max temp7_max_hyst \
	temp7_type temp8_alarm temp8_crit temp8_crit_hyst temp8_input temp8_max \
	temp8_max_hyst temp8_type temp9_alarm temp9_crit temp9_crit_hyst temp9_input \
	temp9_max temp9_max_hyst temp9_type)

vals=(
	0 0 0 0 0 0 0 0 \
	164 0 0 164 0 0 164 0 \
	0 164 0 0 164 0 0 4094 \
	0 0 0 4094 0 0 1094 4094 \
	0 0 1842 4094 0 0 806 4094 \
	0 0 902 4094 0 0 3360 12282 \
	0 0 3360 12282 0 0 3366 12282 \
	0 nct7904 142 2 44 2 127 1 \
	127 1 0 -1000 7000 35250 0 0 \
	4 0 -1000 7000 44000 0 0 4 \
	0 -1000 7000 0 0 0 4 0 \
	-1000 7000 0 0 0 4 0 100000 \
	95000 0 85000 80000 4 0 100000 95000 \
	0 85000 80000 6 0 100000 95000 0 \
	85000 80000 6 0 100000 95000 0 85000 \
	80000 6 0 100000 95000 0 85000 80000 \
	6)

permissions=(
	"-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" \
	"-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-rw-r--r--" "-rw-r--r--" "-rw-r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" \
	"-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" \
	"-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" \
	"-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" \
	"-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" \
	"-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" \
	"-rw-r--r--" "-r--r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" "-r--r--r--" "-rw-r--r--" "-rw-r--r--" \
	"-r--r--r--")

dotest attrs[@] vals[@] permissions[@]
rv=$?

for p in 1 2 3 4
do
	check_range -l 0 -u 255 -b ${base} -r -d 0 -q pwm${p}
	rv=$(($? + ${rv}))
done

modprobe -r i2c-stub 2>/dev/null
modprobe -r nct7904

exit ${rv}
