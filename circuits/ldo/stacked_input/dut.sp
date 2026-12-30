* Series devices share gates to increase error amplifier output resistance.
.subckt stacked_input vref out bias vdd vss
${prefix}1 ref fb in_left1 vss ${nmos} ${inp} M=3
${prefix}2 in_left1 fb in_left2 vss ${nmos} ${inp} M=3
${prefix}3 in_left2 fb src vss ${nmos} ${inp} M=3
${prefix}4 gate vref in_right1 vss ${nmos} ${inp} M=3
${prefix}5 in_right1 vref in_right2 vss ${nmos} ${inp} M=3
${prefix}6 in_right2 vref src vss ${nmos} ${inp} M=3
${prefix}7 ref ref load_left1 vdd ${pmos} ${mir} M=2
${prefix}8 load_left1 ref vdd vdd ${pmos} ${mir} M=2
${prefix}9 gate ref load_right1 vdd ${pmos} ${mir} M=2
${prefix}10 load_right1 ref vdd vdd ${pmos} ${mir} M=2
${prefix}11 src bias vss vss ${nmos} ${tail} M=1
${prefix}12 out gate vdd vdd ${pmos} ${drive} M=16
Rtop out fb 100k
Rbot fb vss 400k
Rzero gate comp 5k
Cgate comp out 'ccpf*1p'
.ends stacked_input
