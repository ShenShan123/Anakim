* Adapted from Analog Circuits SKY130. analogtobi_1071, core. See docs/blocks.md.
.subckt blk_at_1071 vclk1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 vin2 n7 vdd ${pmos} ${mir}
${prefix}6 n9 vin1 n7 vdd ${pmos} ${mir}
${prefix}7 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 n10 vout2 vss vss ${nmos} ${width}
${prefix}9 n11 vout1 vss vss ${nmos} ${width}
${prefix}10 vout1 n9 n10 vss ${nmos} ${width}
${prefix}11 vout2 n8 n11 vss ${nmos} ${width}
${prefix}12 n8 vclk1 vss vss ${nmos} ${width}
${prefix}13 n9 vclk1 vss vss ${nmos} ${width}
.ends blk_at_1071
