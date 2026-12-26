* Adapted from Analog Circuits SKY130. analogtobi_1076, core. See docs/blocks.md.
.subckt blk_at_1076 vclk1 vclk3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 n12 n9 vdd ${pmos} ${mir}
${prefix}2 n12 n8 n9 vdd ${pmos} ${mir}
${prefix}3 vout2 n14 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vin2 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 vin1 n9 vdd ${pmos} ${mir}
${prefix}6 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}8 n11 vclk3 vss vss ${nmos} ${width}
${prefix}9 n8 n12 n11 vss ${nmos} ${width}
${prefix}10 n12 n8 n11 vss ${nmos} ${width}
${prefix}11 n10 n14 vss vss ${nmos} ${width}
${prefix}12 vout2 vin2 n10 n13 ${nmos} ${width}
${prefix}13 vout1 vin1 n10 n13 ${nmos} ${width}
.ends blk_at_1076
