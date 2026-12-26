* Adapted from Analog Circuits SKY130. analogtobi_1895, core. See docs/blocks.md.
.subckt blk_at_1895 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
R8 vb2 vss 10k
${prefix}9 n8 n9 vb2 vss ${nmos} ${width}
${prefix}10 n9 vb2 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n8 vdd vdd ${pmos} ${mir}
.ends blk_at_1895
