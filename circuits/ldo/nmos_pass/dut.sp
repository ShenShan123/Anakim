* Source follower pass device with reversed error amplifier polarity.
.subckt nmos_pass vref out bias vdd vss
${prefix}1 ref vref src vss ${nmos} ${inp}
${prefix}2 gate fb src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 gate ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 vdd gate out vss ${nmos} ${drive} M=8
Rtop out fb 100k
Rbot fb vss 400k
Cgate gate vss 'ccpf*1p'
.ends nmos_pass
