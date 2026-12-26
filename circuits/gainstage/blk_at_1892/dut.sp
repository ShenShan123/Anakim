* Adapted from Analog Circuits SKY130. analogtobi_1892, core. See docs/blocks.md.
.subckt blk_at_1892 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 vb1 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 vb2 vss vss ${nmos} ${width}
${prefix}9 n7 vb2 vss vss ${nmos} ${width}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n9 vdd vdd ${pmos} ${mir}
R12 vb2 n7 10k
.ends blk_at_1892
