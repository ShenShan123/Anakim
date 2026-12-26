* Adapted from Analog Circuits SKY130. analogtobi_2070, core. See docs/blocks.md.
.subckt blk_at_2070 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n7 vin1 n12 vss ${nmos} ${width}
${prefix}3 n8 vin2 n12 vss ${nmos} ${width}
${prefix}4 n12 n9 vss vss ${nmos} ${width}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 n13 vss vss ${nmos} ${width}
${prefix}11 n13 n13 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n10 vdd vdd ${pmos} ${mir}
R15 vb2 vss 10k
${prefix}16 n10 n11 vb2 vss ${nmos} ${width}
${prefix}17 n11 vb2 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n10 vdd vdd ${pmos} ${mir}
.ends blk_at_2070
