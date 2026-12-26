* Adapted from Analog Circuits SKY130. analogtobi_1872, core. See docs/blocks.md.
.subckt blk_at_1872 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 n13 vin2 n9 n12 ${pmos} ${mir}
${prefix}4 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}5 n9 n6 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 vss vss ${nmos} ${width}
${prefix}7 n11 n10 vss vss ${nmos} ${width}
${prefix}8 n13 n13 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n6 n7 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
R12 n7 vss 10k
${prefix}13 vb1 n8 n7 vss ${nmos} ${width}
${prefix}14 n8 n7 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n8 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_1872
