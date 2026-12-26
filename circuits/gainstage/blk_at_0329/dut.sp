* Adapted from Analog Circuits SKY130. analogtobi_0329, core. See docs/blocks.md.
.subckt blk_at_0329 vb1 vb2 vb3 vb4 vb5 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vb5 vss vss ${nmos} ${width}
${prefix}2 n12 vin1 n11 vss ${nmos} ${width}
${prefix}3 n13 vin2 n11 vss ${nmos} ${width}
${prefix}4 n14 vb4 vss vss ${nmos} ${width}
${prefix}5 n15 vb4 vss vss ${nmos} ${width}
${prefix}6 vout1 vb1 n14 vss ${nmos} ${width}
${prefix}7 vout2 vb1 n15 vss ${nmos} ${width}
${prefix}8 vout1 vb2 n12 vdd ${pmos} ${mir}
${prefix}9 vout2 vb2 n13 vdd ${pmos} ${mir}
${prefix}10 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb3 vdd vdd ${pmos} ${mir}
.ends blk_at_0329
