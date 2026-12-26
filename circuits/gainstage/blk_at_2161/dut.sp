* Adapted from Analog Circuits SKY130. analogtobi_2161, core. See docs/blocks.md.
.subckt blk_at_2161 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n9 n9 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n6 n10 ${pmos} ${mir}
${prefix}4 n9 vin1 n6 n10 ${pmos} ${mir}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n7 n11 vss vss ${nmos} ${width}
${prefix}8 n11 n11 vss vss ${nmos} ${width}
${prefix}9 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n8 vdd vdd ${pmos} ${mir}
R12 vdd n11 10k
R13 n8 vss 10k
${prefix}14 n8 n8 n11 vdd ${pmos} ${mir}
.ends blk_at_2161
