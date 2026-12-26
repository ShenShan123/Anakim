* Adapted from Analog Circuits SKY130. analogtobi_0335, core. See docs/blocks.md.
.subckt blk_at_0335 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n10 vss vss ${nmos} ${width}
${prefix}2 n11 n9 vss vss ${nmos} ${width}
${prefix}3 n8 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vss vss ${nmos} ${width}
${prefix}5 n10 vb1 vss vss ${nmos} ${width}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}11 n10 vin2 ib1 vdd ${pmos} ${mir}
${prefix}12 n9 vin1 ib1 vdd ${pmos} ${mir}
.ends blk_at_0335
