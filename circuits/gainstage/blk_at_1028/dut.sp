* Adapted from Analog Circuits SKY130. analogtobi_1028, core. See docs/blocks.md.
.subckt blk_at_1028 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n9 n10 vdd ${pmos} ${mir}
${prefix}2 vout1 n11 n10 vdd ${pmos} ${mir}
${prefix}3 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout2 vb2 vss vss ${nmos} ${width}
${prefix}7 vout1 vb2 vss vss ${nmos} ${width}
${prefix}8 n8 vb2 vss vss ${nmos} ${width}
${prefix}9 n9 vin2 n8 vss ${nmos} ${width}
${prefix}10 n11 vin1 n8 vss ${nmos} ${width}
.ends blk_at_1028
