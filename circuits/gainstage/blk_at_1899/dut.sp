* Adapted from Analog Circuits SKY130. analogtobi_1899, core. See docs/blocks.md.
.subckt blk_at_1899 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 vb3 vb2 vss ${nmos} ${width}
${prefix}9 vb3 vb2 vss vss ${nmos} ${width}
${prefix}10 vb2 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vb3 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_1899
