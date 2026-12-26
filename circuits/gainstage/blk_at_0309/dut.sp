* Adapted from Analog Circuits SKY130. analogtobi_0309, core. See docs/blocks.md.
.subckt blk_at_0309 vb1 vb2 vb3 vb4 vb5 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 vb4 vss vss ${nmos} ${width}
${prefix}2 n14 vb4 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}4 vout2 vb1 n14 vss ${nmos} ${width}
${prefix}5 n16 vb5 n15 vss ${nmos} ${width}
${prefix}6 n12 vin2 n16 vss ${nmos} ${width}
${prefix}7 n15 vout2 vss vss ${nmos} ${width}
${prefix}8 n15 vout1 vss vss ${nmos} ${width}
${prefix}9 n11 vin1 n16 vss ${nmos} ${width}
${prefix}10 vout1 vb2 n11 vdd ${pmos} ${mir}
${prefix}11 vout2 vb2 n12 vdd ${pmos} ${mir}
${prefix}12 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 n12 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_0309
