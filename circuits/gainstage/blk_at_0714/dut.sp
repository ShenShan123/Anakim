* Adapted from Analog Circuits SKY130. analogtobi_0714, core. See docs/blocks.md.
.subckt blk_at_0714 ib1 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n11 n8 vss vss ${nmos} ${width}
${prefix}2 n10 n8 vss vss ${nmos} ${width}
${prefix}3 n8 vb1 n10 vss ${nmos} ${width}
${prefix}4 vout1 vb1 n11 vss ${nmos} ${width}
${prefix}5 n16 vin2 ib1 vss ${nmos} ${width}
${prefix}6 n9 vin1 ib1 vss ${nmos} ${width}
${prefix}7 n8 vb2 n13 vdd ${pmos} ${mir}
${prefix}8 vout1 vb2 n12 vdd ${pmos} ${mir}
${prefix}9 n16 vb2 n14 vdd ${pmos} ${mir}
${prefix}10 n9 vb2 n15 vdd ${pmos} ${mir}
${prefix}11 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n14 n16 vdd vdd ${pmos} ${mir}
${prefix}14 n15 n9 vdd vdd ${pmos} ${mir}
C15 vout1 vss 1p
.ends blk_at_0714
