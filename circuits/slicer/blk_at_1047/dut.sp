* Adapted from Analog Circuits SKY130. analogtobi_1047, core. See docs/blocks.md.
.subckt blk_at_1047 vclk1 vclk2 vclk3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}3 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}5 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 vout2 n11 vdd ${pmos} ${mir}
${prefix}7 vout2 vout1 n11 vdd ${pmos} ${mir}
${prefix}8 n13 vclk3 n10 vss ${nmos} ${width}
${prefix}9 n14 vclk3 n10 vss ${nmos} ${width}
${prefix}10 n10 vclk1 vss vss ${nmos} ${width}
${prefix}11 n12 vin1 n13 vss ${nmos} ${width}
${prefix}12 n9 vin2 n14 vss ${nmos} ${width}
${prefix}13 vout1 n12 vss vss ${nmos} ${width}
${prefix}14 vout1 vout2 vss vss ${nmos} ${width}
${prefix}15 vout2 vout1 vss vss ${nmos} ${width}
${prefix}16 vout2 n9 vss vss ${nmos} ${width}
.ends blk_at_1047
