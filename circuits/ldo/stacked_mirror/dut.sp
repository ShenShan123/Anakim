* Series devices share gates to increase error amplifier output resistance.
.subckt stacked_mirror vref out bias vdd vss
${prefix}1 ref fb in_left1 vss ${nmos} ${inp} M=2
${prefix}2 in_left1 fb src vss ${nmos} ${inp} M=2
${prefix}3 gate vref in_right1 vss ${nmos} ${inp} M=2
${prefix}4 in_right1 vref src vss ${nmos} ${inp} M=2
${prefix}5 ref ref load_left1 vdd ${pmos} ${mir} M=3
${prefix}6 load_left1 ref load_left2 vdd ${pmos} ${mir} M=3
${prefix}7 load_left2 ref vdd vdd ${pmos} ${mir} M=3
${prefix}8 gate ref load_right1 vdd ${pmos} ${mir} M=3
${prefix}9 load_right1 ref load_right2 vdd ${pmos} ${mir} M=3
${prefix}10 load_right2 ref vdd vdd ${pmos} ${mir} M=3
${prefix}11 src bias vss vss ${nmos} ${tail} M=1
${prefix}12 out gate vdd vdd ${pmos} ${drive} M=8
Rtop out fb 100k
Rbot fb vss 400k
Rzero gate comp 5k
Cgate comp out 'ccpf*1p'
.ends stacked_mirror
