* Series devices share gates to increase error amplifier output resistance.
.subckt stacked_pair vref out bias vdd vss
${prefix}1 ref fb in_left1 vss ${nmos} ${inp} M=2
${prefix}2 in_left1 fb src vss ${nmos} ${inp} M=2
${prefix}3 gate vref in_right1 vss ${nmos} ${inp} M=2
${prefix}4 in_right1 vref src vss ${nmos} ${inp} M=2
${prefix}5 ref ref load_left1 vdd ${pmos} ${mir} M=2
${prefix}6 load_left1 ref vdd vdd ${pmos} ${mir} M=2
${prefix}7 gate ref load_right1 vdd ${pmos} ${mir} M=2
${prefix}8 load_right1 ref vdd vdd ${pmos} ${mir} M=2
${prefix}9 src bias vss vss ${nmos} ${tail} M=1
${prefix}10 out gate vdd vdd ${pmos} ${drive} M=16
Rtop out fb 100k
Rbot fb vss 400k
Rzero gate comp 5k
Cgate comp out 'ccpf*1p'
.ends stacked_pair
