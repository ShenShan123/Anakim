* Adapted from Analog Circuits SKY130. analogtobi_0304, core. See docs/blocks.md.
.subckt blk_at_0304 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 n9 vin1 n11 vss ${nmos} ${width}
${prefix}3 n12 vin2 n11 vss ${nmos} ${width}
${prefix}4 vout1 vb1 n9 vss ${nmos} ${width}
${prefix}5 vout2 vb1 n12 vss ${nmos} ${width}
${prefix}6 n11 n13 vss vss ${nmos} ${width}
${prefix}7 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 vb2 n8 vdd ${pmos} ${mir}
${prefix}9 vout2 vb2 n10 vdd ${pmos} ${mir}
${prefix}10 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_0304
