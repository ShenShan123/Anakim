* Adapted from Analog Circuits SKY130. analogtobi_1079, core. See docs/blocks.md.
.subckt blk_at_1079 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n13 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}10 n14 vclk1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vss vss ${nmos} ${width}
${prefix}12 n13 n10 vss vss ${nmos} ${width}
${prefix}13 vout2 vout1 n11 vss ${nmos} ${width}
${prefix}14 vout1 vout2 n13 vss ${nmos} ${width}
${prefix}15 n10 vclk2 vss vss ${nmos} ${width}
${prefix}16 n12 vclk2 vss vss ${nmos} ${width}
${prefix}17 n8 vclk1 vss vss ${nmos} ${width}
${prefix}18 n9 vin2 n8 vss ${nmos} ${width}
${prefix}19 n14 vin1 n8 vss ${nmos} ${width}
.ends blk_at_1079
