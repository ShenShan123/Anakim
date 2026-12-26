* Adapted from Analog Circuits SKY130. analogtobi_1838, core. See docs/blocks.md.
.subckt blk_at_1838 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 vout1 n13 vss vss ${nmos} ${width}
${prefix}3 n12 vin1 n11 vss ${nmos} ${width}
${prefix}4 n9 vin2 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n8 vdd vdd ${pmos} ${mir}
R14 vb2 vss 10k
${prefix}15 n8 n10 vb2 vss ${nmos} ${width}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1838
